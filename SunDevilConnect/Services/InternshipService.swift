//
//  InternshipService.swift
//  SunDevilConnect
//
//  Created by Ahmed Saniad Meftah on 4/16/26.
//


import Foundation

protocol InternshipServiceProtocol {
    func fetchInternships() async throws -> [InternshipPosting]
}

struct InternshipService: InternshipServiceProtocol {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func fetchInternships() async throws -> [InternshipPosting] {
        let readme = try await fetchSimplifyJobsReadme()
        let postings = SimplifyJobsInternshipParser.postings(from: readme)

        guard !postings.isEmpty else {
            throw InternshipServiceError.noInternshipsFound
        }

        return postings
    }

    private func fetchSimplifyJobsReadme() async throws -> String {
        guard let url = URL(string: "https://api.github.com/repos/SimplifyJobs/Summer2026-Internships/contents/README.md?ref=dev") else {
            throw InternshipServiceError.invalidURL
        }

        var request = URLRequest(url: url)
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        request.setValue("SunDevilConnect", forHTTPHeaderField: "User-Agent")

        let (data, response) = try await session.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse,
              200..<300 ~= httpResponse.statusCode else {
            throw InternshipServiceError.invalidResponse
        }

        let decodedResponse = try JSONDecoder().decode(GitHubContentsResponse.self, from: data)

        if let content = decodedResponse.decodedContent {
            return content
        }

        if let downloadURL = decodedResponse.downloadURL {
            let (rawData, rawResponse) = try await session.data(from: downloadURL)
            guard let httpResponse = rawResponse as? HTTPURLResponse,
                  200..<300 ~= httpResponse.statusCode,
                  let markdown = String(data: rawData, encoding: .utf8) else {
                throw InternshipServiceError.invalidResponse
            }

            return markdown
        }

        throw InternshipServiceError.invalidResponse
    }
}

enum InternshipServiceError: Error {
    case invalidURL
    case invalidResponse
    case noInternshipsFound
}

private struct GitHubContentsResponse: Decodable {
    let content: String?
    let encoding: String?
    let downloadURL: URL?

    enum CodingKeys: String, CodingKey {
        case content
        case encoding
        case downloadURL = "download_url"
    }

    var decodedContent: String? {
        guard let content else { return nil }

        switch encoding?.lowercased() {
        case nil, "utf-8":
            return content
        case "base64":
            guard let data = Data(base64Encoded: content, options: [.ignoreUnknownCharacters]) else {
                return nil
            }

            return String(data: data, encoding: .utf8)
        default:
            return nil
        }
    }
}

private enum SimplifyJobsInternshipParser {
    private static let sectionRegex = try! NSRegularExpression(
        pattern: #"##\s+(.+? Internship Roles)\s+.*?<tbody>(.*?)</tbody>"#,
        options: [.dotMatchesLineSeparators]
    )
    private static let rowRegex = try! NSRegularExpression(
        pattern: #"<tr>(.*?)</tr>"#,
        options: [.dotMatchesLineSeparators]
    )
    private static let cellRegex = try! NSRegularExpression(
        pattern: #"<td>(.*?)</td>"#,
        options: [.dotMatchesLineSeparators]
    )
    private static let hrefRegex = try! NSRegularExpression(
        pattern: #"href=\"([^\"]+)\""#,
        options: []
    )
    private static let tagRegex = try! NSRegularExpression(
        pattern: #"<[^>]+>"#,
        options: [.dotMatchesLineSeparators]
    )
    private static let stateAbbreviationRegex = try! NSRegularExpression(
        pattern: #"(?:^|[^A-Z])(AL|AK|AZ|AR|CA|CO|CT|DC|DE|FL|GA|HI|IA|ID|IL|IN|KS|KY|LA|MA|MD|ME|MI|MN|MO|MS|MT|NC|ND|NE|NH|NJ|NM|NV|NY|OH|OK|OR|PA|RI|SC|SD|TN|TX|UT|VA|VT|WA|WI|WV|WY)(?:$|[^A-Z])"#,
        options: []
    )

    private static let arizonaKeywords = [
        " arizona",
        ", az",
        "phoenix",
        "tempe",
        "tucson",
        "scottsdale",
        "mesa",
        "chandler",
        "glendale"
    ]

    private static let unitedStatesKeywords = [
        "remote in usa",
        "remote in us",
        "remote - usa",
        "remote - us",
        "united states",
        " usa",
        "u.s.",
        "us-based",
        "nationwide",
        "new york city",
        "nyc",
        "sf",
        "san francisco",
        "bay area"
    ]

    private static let unitedStatesNames = [
        "alabama", "alaska", "arizona", "arkansas", "california", "colorado",
        "connecticut", "delaware", "district of columbia", "florida", "georgia",
        "hawaii", "idaho", "illinois", "indiana", "iowa", "kansas", "kentucky",
        "louisiana", "maine", "maryland", "massachusetts", "michigan",
        "minnesota", "mississippi", "missouri", "montana", "nebraska", "nevada",
        "new hampshire", "new jersey", "new mexico", "new york", "north carolina",
        "north dakota", "ohio", "oklahoma", "oregon", "pennsylvania",
        "rhode island", "south carolina", "south dakota", "tennessee", "texas",
        "utah", "vermont", "virginia", "washington", "west virginia",
        "wisconsin", "wyoming"
    ]

    static func postings(from readme: String) -> [InternshipPosting] {
        let readmeRange = NSRange(readme.startIndex..., in: readme)
        let sectionMatches = sectionRegex.matches(in: readme, options: [], range: readmeRange)

        var rankedPostings: [RankedPosting] = []
        var seenIDs = Set<String>()
        var sourceIndex = 0

        for sectionMatch in sectionMatches {
            guard let sectionTitleRange = Range(sectionMatch.range(at: 1), in: readme),
                  let bodyRange = Range(sectionMatch.range(at: 2), in: readme) else {
                continue
            }

            let sectionTitle = String(readme[sectionTitleRange])
            let category = normalizedCategory(from: sectionTitle)
            let tableBody = String(readme[bodyRange])

            var previousCompany = ""
            let rowMatches = rowRegex.matches(in: tableBody, options: [], range: NSRange(tableBody.startIndex..., in: tableBody))

            for rowMatch in rowMatches {
                guard let rowRange = Range(rowMatch.range(at: 1), in: tableBody) else {
                    continue
                }

                let rowHTML = String(tableBody[rowRange])
                let cells = cellContents(from: rowHTML)
                guard cells.count >= 5 else { continue }

                let companyText = plainText(from: cells[0])
                let company = normalizedCompany(from: companyText, previousCompany: previousCompany)
                if !company.isEmpty {
                    previousCompany = company
                }

                guard !company.isEmpty else { continue }

                let title = plainText(from: cells[1])
                let location = plainText(from: cells[2])
                guard let priority = locationPriority(for: location),
                      let applicationURL = firstURL(in: cells[3]) else {
                    continue
                }

                let ageText = plainText(from: cells[4])
                let postingID = "simplify-\(applicationURL.absoluteString)"
                guard seenIDs.insert(postingID).inserted else { continue }

                let posting = InternshipPosting(
                    id: postingID,
                    title: title,
                    company: company,
                    location: location,
                    summary: "\(category) internship from the list.",
                    applicationURL: applicationURL,
                    postedDate: postedDateText(from: ageText),
                    sourceName: "Check Code"
                )

                rankedPostings.append(
                    RankedPosting(
                        posting: posting,
                        priority: priority,
                        ageScore: ageScore(from: ageText),
                        sourceIndex: sourceIndex
                    )
                )
                sourceIndex += 1
            }
        }

        return rankedPostings
            .sorted { lhs, rhs in
                if lhs.priority != rhs.priority {
                    return lhs.priority < rhs.priority
                }

                if lhs.ageScore != rhs.ageScore {
                    return lhs.ageScore < rhs.ageScore
                }

                return lhs.sourceIndex < rhs.sourceIndex
            }
            .map(\.posting)
    }

    private static func cellContents(from rowHTML: String) -> [String] {
        let rowRange = NSRange(rowHTML.startIndex..., in: rowHTML)
        return cellRegex.matches(in: rowHTML, options: [], range: rowRange).compactMap { match in
            guard let range = Range(match.range(at: 1), in: rowHTML) else { return nil }
            return String(rowHTML[range])
        }
    }

    private static func normalizedCompany(from text: String, previousCompany: String) -> String {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty || trimmed == "↳" {
            return previousCompany
        }
        return trimmed
    }

    private static func normalizedCategory(from heading: String) -> String {
        let withoutSuffix = heading.replacingOccurrences(of: " Internship Roles", with: "")
        let meaningfulWords = withoutSuffix
            .components(separatedBy: .whitespacesAndNewlines)
            .filter { $0.rangeOfCharacter(from: .letters) != nil }
        let normalized = meaningfulWords.joined(separator: " ").trimmingCharacters(in: .whitespacesAndNewlines)
        return normalized.isEmpty ? "Tech" : normalized
    }

    private static func plainText(from html: String) -> String {
        let normalizedBreaks = html
            .replacingOccurrences(of: "<br>", with: ", ")
            .replacingOccurrences(of: "<br/>", with: ", ")
            .replacingOccurrences(of: "<br />", with: ", ")
            .replacingOccurrences(of: "</summary>", with: ": ")

        let htmlFree = tagRegex.stringByReplacingMatches(
            in: normalizedBreaks,
            options: [],
            range: NSRange(normalizedBreaks.startIndex..., in: normalizedBreaks),
            withTemplate: " "
        )

        let withoutEntities = htmlFree
            .replacingOccurrences(of: "&nbsp;", with: " ")
            .replacingOccurrences(of: "&amp;", with: "&")
            .replacingOccurrences(of: "&quot;", with: "\"")
            .replacingOccurrences(of: "&#39;", with: "'")
            .replacingOccurrences(of: "&ndash;", with: "-")
            .replacingOccurrences(of: "&mdash;", with: "-")

        return withoutEntities
            .components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func firstURL(in html: String) -> URL? {
        let range = NSRange(html.startIndex..., in: html)
        guard let match = hrefRegex.firstMatch(in: html, options: [], range: range),
              let urlRange = Range(match.range(at: 1), in: html) else {
            return nil
        }

        return URL(string: String(html[urlRange]))
    }

    private static func locationPriority(for location: String) -> Int? {
        let lowercasedLocation = location.lowercased()
        if arizonaKeywords.contains(where: lowercasedLocation.contains) {
            return 0
        }

        if isUnitedStatesLocation(lowercasedLocation, originalLocation: location) {
            return 1
        }

        return nil
    }

    private static func isUnitedStatesLocation(_ lowercasedLocation: String, originalLocation: String) -> Bool {
        if unitedStatesKeywords.contains(where: lowercasedLocation.contains) {
            return true
        }

        if unitedStatesNames.contains(where: lowercasedLocation.contains) {
            return true
        }

        let uppercaseLocation = originalLocation.uppercased()
        let range = NSRange(uppercaseLocation.startIndex..., in: uppercaseLocation)
        return stateAbbreviationRegex.firstMatch(in: uppercaseLocation, options: [], range: range) != nil
    }

    private static func postedDateText(from ageText: String) -> String {
        let normalized = ageText.lowercased()

        if normalized == "0d" || normalized == "0h" {
            return "Posted today"
        }

        if let value = Int(normalized.dropLast()) {
            if normalized.hasSuffix("h") {
                return "Posted \(value) hour\(value == 1 ? "" : "s") ago"
            }
            if normalized.hasSuffix("d") {
                return "Posted \(value) day\(value == 1 ? "" : "s") ago"
            }
            if normalized.hasSuffix("w") {
                return "Posted \(value) week\(value == 1 ? "" : "s") ago"
            }
        }

        if normalized.hasSuffix("mo"),
           let value = Int(normalized.dropLast(2)) {
            return "Posted \(value) month\(value == 1 ? "" : "s") ago"
        }

        return "Recently posted"
    }

    private static func ageScore(from ageText: String) -> Int {
        let normalized = ageText.lowercased()

        if normalized.hasSuffix("h"),
           let value = Int(normalized.dropLast()) {
            return value
        }

        if normalized.hasSuffix("d"),
           let value = Int(normalized.dropLast()) {
            return value * 24
        }

        if normalized.hasSuffix("w"),
           let value = Int(normalized.dropLast()) {
            return value * 7 * 24
        }

        if normalized.hasSuffix("mo"),
           let value = Int(normalized.dropLast(2)) {
            return value * 30 * 24
        }

        return Int.max
    }
}

private struct RankedPosting {
    let posting: InternshipPosting
    let priority: Int
    let ageScore: Int
    let sourceIndex: Int
}
