//
//  StudySessionsView.swift
//  SunDevilConnect
//
//  Created by Ahmed Saniad Meftah on 3/12/26.
//


import SwiftData
import SwiftUI

struct StudySessionsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \StudySession.startTime, order: .forward) private var allSessions: [StudySession]
    @StateObject private var viewModel = StudySessionsViewModel()
    @State private var showingCreateSession = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Picker("Filter", selection: $viewModel.selectedFilter) {
                        ForEach(StudySessionsViewModel.Filter.allCases) { filter in
                            Text(filter.rawValue).tag(filter)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                let filteredSessions = viewModel.filteredSessions(from: allSessions)
                if filteredSessions.isEmpty {
                    Section {
                        ContentUnavailableView(
                            "No matching sessions",
                            systemImage: "magnifyingglass",
                            description: Text("Try changing the search text, switching the filter, or creating a new session.")
                        )
                    }
                } else {
                    Section("Upcoming Sessions") {
                        ForEach(filteredSessions, id: \.id) { session in
                            StudySessionRow(
                                session: session,
                                onFavoriteTapped: {
                                    viewModel.toggleFavorite(for: session, in: modelContext)
                                }
                            )
                        }
                        .onDelete { offsets in
                            viewModel.delete(at: offsets, from: filteredSessions, in: modelContext)
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Study Sessions")
            .searchable(text: $viewModel.searchText, prompt: "Search by course, topic, or location")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.resetDraft()
                        showingCreateSession = true
                    } label: {
                        Label("Create Session", systemImage: "plus.circle.fill")
                    }
                }
            }
            .sheet(isPresented: $showingCreateSession) {
                NavigationStack {
                    CreateStudySessionView(viewModel: viewModel)
                }
            }
            .task {
                viewModel.seedIfNeeded(in: modelContext, existingCount: allSessions.count)
            }
        }
    }
}

private struct StudySessionRow: View {
    let session: StudySession
    let onFavoriteTapped: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(session.courseCode)
                        .font(.headline)
                    Text(session.topic)
                        .font(.subheadline.weight(.medium))
                }

                Spacer()

                Button(action: onFavoriteTapped) {
                    Image(systemName: session.isFavorite ? "star.fill" : "star")
                        .foregroundStyle(session.isFavorite ? .yellow : .secondary)
                }
                .buttonStyle(.plain)
            }

            Label(session.locationName, systemImage: "mappin.and.ellipse")
                .font(.footnote)
                .foregroundStyle(.secondary)

            Label(
                session.startTime.formatted(date: .abbreviated, time: .shortened),
                systemImage: "clock"
            )
            .font(.footnote)
            .foregroundStyle(.secondary)

            Text("\(session.durationMinutes) mins • Max \(session.participantLimit) students")
                .font(.footnote)
                .foregroundStyle(.secondary)

            if !session.notes.isEmpty {
                Text(session.notes)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}
