import Foundation

enum MockData {
    static let campusLocationOptions: [CampusLocationOption] = [
        CampusLocationOption(
            name: "Hayden Library",
            query: "Hayden Library, Arizona State University, Tempe, AZ"
        ),
        CampusLocationOption(
            name: "Noble Library",
            query: "Noble Library, Arizona State University, Tempe, AZ"
        ),
        CampusLocationOption(
            name: "Memorial Union",
            query: "Memorial Union, Arizona State University, Tempe, AZ"
        ),
        CampusLocationOption(
            name: "SDFC",
            query: "Sun Devil Fitness Complex, Arizona State University, Tempe, AZ"
        ),
        CampusLocationOption(
            name: "Engineering Center",
            query: "Engineering Center G Wing, Arizona State University, Tempe, AZ"
        )
    ]

    static let events: [CampusEvent] = [
        CampusEvent(
            title: "Fulton Schools Networking Night",
            locationName: "Memorial Union",
            locationQuery: "Memorial Union, Arizona State University, Tempe, AZ",
            dateText: "Tue 6:00 PM",
            summary: "Meet recruiters, alumni, and student org leaders in one evening."
        ),
        CampusEvent(
            title: "Robotics Club Build Session",
            locationName: "Engineering Center",
            locationQuery: "Engineering Center G Wing, Arizona State University, Tempe, AZ",
            dateText: "Wed 5:30 PM",
            summary: "Open lab night for prototyping and team collaboration."
        ),
        CampusEvent(
            title: "Startup Pitch Practice",
            locationName: "Hayden Library",
            locationQuery: "Hayden Library, Arizona State University, Tempe, AZ",
            dateText: "Thu 4:00 PM",
            summary: "Short pitches, peer feedback, and founder Q&A."
        )
    ]

    static let foodSpots: [FoodSpot] = [
        FoodSpot(
            name: "Pitchforks",
            category: "Campus Dining",
            locationName: "Memorial Union",
            locationQuery: "Pitchforks, Memorial Union, Arizona State University, Tempe, AZ",
            detailText: "Reliable all-day dining inside the MU."
        ),
        FoodSpot(
            name: "Engrained Cafe",
            category: "Cafe",
            locationName: "College Avenue Commons",
            locationQuery: "Engrained Cafe, Tempe, AZ",
            detailText: "Solid coffee and lunch stop near central campus."
        ),
        FoodSpot(
            name: "Dutch Bros",
            category: "Coffee",
            locationName: "Rural Road",
            locationQuery: "Dutch Bros, Rural Road, Tempe, AZ",
            detailText: "Quick caffeine run before or after class."
        )
    ]
// These are Mock data from phase 1 which is hidded in Phase 2 and Ive coded it to show this if for some reason JSON fails which it didnt this far
    static let internships: [InternshipPosting] = [
        InternshipPosting(
            id: "sample-intel",
            title: "Software Engineering Intern",
            company: "Intel",
            location: "Chandler, AZ",
            summary: "Support mobile and backend feature delivery, test automation, and engineering documentation.",
            applicationURL: URL(string: "https://www.intel.com")!,
            postedDate: "Posted 2 days ago"
        ),
        InternshipPosting(
            id: "sample-amex",
            title: "iOS Developer Intern",
            company: "American Express",
            location: "Phoenix, AZ",
            summary: "Work with Swift, UIKit, and modern mobile tooling on production customer experiences.",
            applicationURL: URL(string: "https://www.americanexpress.com")!,
            postedDate: "Posted 4 days ago"
        ),
        InternshipPosting(
            id: "sample-honeywell",
            title: "Product Engineering Intern",
            company: "Honeywell",
            location: "Tempe, AZ",
            summary: "Collaborate across software, testing, and systems teams to deliver product improvements.",
            applicationURL: URL(string: "https://www.honeywell.com")!,
            postedDate: "Posted 1 week ago"
        )
    ]

    static var seededStudySessions: [StudySession] {
        [
            makeStudySession(
                courseCode: "CSE 335",
                topic: "MVVM Architecture Review",
                locationName: "Hayden Library",
                dayOffset: 0,
                hour: 18,
                minute: 0,
                durationMinutes: 90,
                participantLimit: 5,
                notes: "Bring your project proposal and UML questions."
            ),
            makeStudySession(
                courseCode: "MAT 266",
                topic: "Exam 2 Practice Problems",
                locationName: "Noble Library",
                dayOffset: 1,
                hour: 16,
                minute: 30,
                durationMinutes: 60,
                participantLimit: 4,
                notes: "Focus on series and polar coordinates."
            ),
            makeStudySession(
                courseCode: "SER 334",
                topic: "Database Schema Brainstorm",
                locationName: "Engineering Center",
                dayOffset: 2,
                hour: 17,
                minute: 15,
                durationMinutes: 75,
                participantLimit: 6,
                notes: "We are sketching the first data model for the project."
            )
        ]
    }

    static func locationQuery(for locationName: String) -> String {
        campusLocationOptions.first(where: { $0.name == locationName })?.query ??
            "\(locationName), Arizona State University, Tempe, AZ"
    }

    static var locationNames: [String] {
        campusLocationOptions.map(\.name)
    }

    private static func makeStudySession(
        courseCode: String,
        topic: String,
        locationName: String,
        dayOffset: Int,
        hour: Int,
        minute: Int,
        durationMinutes: Int,
        participantLimit: Int,
        notes: String
    ) -> StudySession {
        StudySession(
            courseCode: courseCode,
            topic: topic,
            locationName: locationName,
            locationQuery: locationQuery(for: locationName),
            startTime: sessionDate(dayOffset: dayOffset, hour: hour, minute: minute),
            durationMinutes: durationMinutes,
            participantLimit: participantLimit,
            notes: notes
        )
    }

    private static func sessionDate(dayOffset: Int, hour: Int, minute: Int) -> Date {
        let calendar = Calendar.current
        let baseDate = calendar.date(byAdding: .day, value: dayOffset, to: Date()) ?? Date()
        return calendar.date(
            bySettingHour: hour,
            minute: minute,
            second: 0,
            of: baseDate
        ) ?? Date()
    }
}
