import Foundation

final class HomeViewModel {
    func summaryCards(studySessions: [StudySession]) -> [HomeSummaryCard] {
        [
            HomeSummaryCard(
                title: "Study Sessions",
                value: "\(studySessions.count)",
                subtitle: nextSessionSubtitle(from: studySessions)
            ),
            HomeSummaryCard(
                title: "Events This Week",
                value: "\(MockData.events.count)",
                subtitle: MockData.events.first?.title ?? "Campus events coming soon"
            ),
            HomeSummaryCard(
                title: "Food Picks",
                value: "\(MockData.foodSpots.count)",
                subtitle: MockData.foodSpots.first?.name ?? "Nearby food spots"
            ),
            HomeSummaryCard(
                title: "Internships",
                value: "Live",
                subtitle: "JSON API + UITableView"
            )
        ]
    }

    func mapLocationDescriptors(studySessions: [StudySession]) -> [LocationDescriptor] {
        let sessionItems = studySessions.prefix(3).map { session in
            LocationDescriptor(
                id: "session-\(session.id.uuidString)",
                title: session.courseCode,
                subtitle: session.locationName,
                query: session.locationQuery,
                kind: .studySession
            )
        }

        let eventItems = MockData.events.map { event in
            LocationDescriptor(
                id: "event-\(event.id.uuidString)",
                title: event.title,
                subtitle: event.locationName,
                query: event.locationQuery,
                kind: .event
            )
        }

        let foodItems = MockData.foodSpots.map { spot in
            LocationDescriptor(
                id: "food-\(spot.id.uuidString)",
                title: spot.name,
                subtitle: spot.locationName,
                query: spot.locationQuery,
                kind: .food
            )
        }

        return sessionItems + eventItems + foodItems
    }

    func todaysSessions(from studySessions: [StudySession]) -> [StudySession] {
        let calendar = Calendar.current
        return studySessions
            .filter { calendar.isDateInToday($0.startTime) }
            .sorted { $0.startTime < $1.startTime }
    }

    private func nextSessionSubtitle(from studySessions: [StudySession]) -> String {
        guard let nextSession = studySessions.sorted(by: { $0.startTime < $1.startTime }).first else {
            return "Create the first session"
        }

        return "\(nextSession.courseCode) at \(nextSession.startTime.formatted(date: .omitted, time: .shortened))"
    }
}
