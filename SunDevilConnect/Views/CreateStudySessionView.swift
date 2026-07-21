//
//  CreateStudySessionView.swift
//  SunDevilConnect
//
//  Created by Ahmed Saniad Meftah on 3/10/26.
//

import SwiftData
import SwiftUI

struct CreateStudySessionView: View {
    @ObservedObject var viewModel: StudySessionsViewModel

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        Form {
            Section("Basics") {
                TextField("Course Code", text: $viewModel.draftCourseCode)
                    .textInputAutocapitalization(.characters)

                TextField("Topic", text: $viewModel.draftTopic)

                Picker("Campus Location", selection: $viewModel.draftLocationName) {
                    ForEach(viewModel.locationNames, id: \.self) { locationName in
                        Text(locationName).tag(locationName)
                    }
                }
            }

            Section("Schedule") {
                DatePicker("Start Time", selection: $viewModel.draftStartTime)

                Stepper("Duration: \(viewModel.draftDurationMinutes) mins", value: $viewModel.draftDurationMinutes, in: 30...180, step: 15)

                Stepper("Participant Limit: \(viewModel.draftParticipantLimit)", value: $viewModel.draftParticipantLimit, in: 2...12)
            }

            Section("Notes") {
                TextField("Optional notes", text: $viewModel.draftNotes, axis: .vertical)
                    .lineLimit(3...5)
            }

            Section {
                Text("Saved locations are fixed on the campus map with MapKit search, so the app is not relying on hardcoded latitude and longitude values.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("New Session")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") {
                    viewModel.resetDraft()
                    dismiss()
                }
            }

            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    viewModel.saveDraft(in: modelContext)
                    dismiss()
                }
                .disabled(!viewModel.canSaveDraft)
            }
        }
    }
}
