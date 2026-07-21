import Combine
import Foundation
import SwiftData

@MainActor
final class StudySessionsViewModel: ObservableObject {
    enum Filter: String, CaseIterable, Identifiable {
        case all = "All"
        case favorites = "Favorites"

        var id: String { rawValue }
    }

    @Published var searchText = ""
    @Published var selectedFilter: Filter = .all
    @Published var draftCourseCode = ""
    @Published var draftTopic = ""
    @Published var draftLocationName = MockData.locationNames.first ?? "Hayden Library"
    @Published var draftStartTime = Calendar.current.date(byAdding: .hour, value: 1, to: Date()) ?? Date()
    @Published var draftDurationMinutes = 60
    @Published var draftParticipantLimit = 4
    @Published var draftNotes = ""

    private var didSeed = false

    var locationNames: [String] {
        MockData.locationNames
    }

    var canSaveDraft: Bool {
        !draftCourseCode.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !draftTopic.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func filteredSessions(from sessions: [StudySession]) -> [StudySession] {
        sessions
            .filter(matchesFilter)
            .filter(matchesSearch)
            .sorted { $0.startTime < $1.startTime }
    }

    func seedIfNeeded(in context: ModelContext, existingCount: Int) {
        guard !didSeed else { return }
        didSeed = true

        guard existingCount == 0 else { return }

        MockData.seededStudySessions.forEach(context.insert)
        try? context.save()
    }

    func saveDraft(in context: ModelContext) {
        let session = StudySession(
            courseCode: draftCourseCode.uppercased(),
            topic: draftTopic,
            locationName: draftLocationName,
            locationQuery: MockData.locationQuery(for: draftLocationName),
            startTime: draftStartTime,
            durationMinutes: draftDurationMinutes,
            participantLimit: draftParticipantLimit,
            notes: draftNotes
        )

        context.insert(session)
        try? context.save()
        resetDraft()
    }

    func toggleFavorite(for session: StudySession, in context: ModelContext) {
        session.isFavorite.toggle()
        try? context.save()
    }

    func delete(at offsets: IndexSet, from sessions: [StudySession], in context: ModelContext) {
        offsets.map { sessions[$0] }.forEach(context.delete)
        try? context.save()
    }

    func resetDraft() {
        draftCourseCode = ""
        draftTopic = ""
        draftLocationName = MockData.locationNames.first ?? "Hayden Library"
        draftStartTime = Calendar.current.date(byAdding: .hour, value: 1, to: Date()) ?? Date()
        draftDurationMinutes = 60
        draftParticipantLimit = 4
        draftNotes = ""
    }

    private func matchesFilter(_ session: StudySession) -> Bool {
        switch selectedFilter {
        case .all:
            return true
        case .favorites:
            return session.isFavorite
        }
    }

    private func matchesSearch(_ session: StudySession) -> Bool {
        let trimmedSearch = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedSearch.isEmpty else { return true }

        let query = trimmedSearch.lowercased()
        return session.courseCode.lowercased().contains(query) ||
            session.topic.lowercased().contains(query) ||
            session.locationName.lowercased().contains(query)
    }
}
