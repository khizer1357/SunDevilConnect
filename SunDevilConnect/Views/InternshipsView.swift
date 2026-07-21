//
//  InternshipsView.swift
//  SunDevilConnect
//
//  Created by Ahmed Saniad Meftah on 4/16/26.
//


import SwiftUI
import UIKit

struct InternshipsView: View {
    @StateObject private var viewModel = InternshipsViewModel()

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Live Internship Feed")
                        .font(.headline)
                    Text("This has a UIKit 'UITableView' inside SwiftUI and loads live internship results.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal)
                .padding(.top, 8)

                if let errorMessage = viewModel.errorMessage {
                    Text(errorMessage)
                        .font(.footnote)
                        .foregroundStyle(.orange)
                        .padding(.horizontal)
                }

                if viewModel.isLoading && viewModel.postings.isEmpty {
                    Spacer()
                    ProgressView("Loading internships...")
                        .frame(maxWidth: .infinity)
                    Spacer()
                } else {
                    InternshipTableView(
                        postings: viewModel.postings,
                        onSelect: { posting in
                            viewModel.selectedPosting = posting
                        }
                    )
                }

                Text("Arizona internships are shown first, followed by the rest of the United States Local sample data only appears if the live feed fails.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)
                    .padding(.bottom, 8)
            }
            .navigationTitle("Internships")
            .task {
                await viewModel.loadIfNeeded()
            }
            .sheet(item: $viewModel.selectedPosting) { posting in
                InternshipDetailView(
                    posting: posting,
                    isSaved: viewModel.isSaved(posting)
                ) {
                    viewModel.toggleSaved(for: posting)
                }
            }
        }
    }
}

private struct InternshipDetailView: View {
    let posting: InternshipPosting
    let isSaved: Bool
    let onToggleSaved: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(posting.title)
                        .font(.title2.bold())

                    Text(posting.company)
                        .font(.headline)
                        .foregroundStyle(.secondary)

                    Label(posting.location, systemImage: "mappin.and.ellipse")
                        .foregroundStyle(.secondary)

                    Label(posting.postedDate, systemImage: "calendar")
                        .foregroundStyle(.secondary)

                    Text(posting.summary)
                        .font(.body)

                    Text("Source: \(posting.sourceName)")
                        .font(.footnote)
                        .foregroundStyle(.secondary)

                    Button(isSaved ? "Remove Bookmark" : "Save Internship") {
                        onToggleSaved()
                    }
                    .buttonStyle(.borderedProminent)

                    Link("Open Listing", destination: posting.applicationURL)
                        .buttonStyle(.bordered)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .navigationTitle("Details")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

private struct InternshipTableView: UIViewRepresentable {
    let postings: [InternshipPosting]
    let onSelect: (InternshipPosting) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeUIView(context: Context) -> UITableView {
        let tableView = UITableView(frame: .zero, style: .insetGrouped)
        tableView.dataSource = context.coordinator
        tableView.delegate = context.coordinator
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 92
        return tableView
    }

    func updateUIView(_ uiView: UITableView, context: Context) {
        context.coordinator.parent = self
        uiView.reloadData()
    }

    final class Coordinator: NSObject, UITableViewDataSource, UITableViewDelegate {
        var parent: InternshipTableView

        init(parent: InternshipTableView) {
            self.parent = parent
        }

        func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
            parent.postings.count
        }

        func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
            let identifier = "InternshipCell"
            let cell = tableView.dequeueReusableCell(withIdentifier: identifier) ??
                UITableViewCell(style: .subtitle, reuseIdentifier: identifier)

            let posting = parent.postings[indexPath.row]
            var content = cell.defaultContentConfiguration()
            content.text = posting.isSaved ? "Saved • \(posting.title)" : posting.title
            content.textProperties.numberOfLines = 2
            content.secondaryText = "\(posting.company) • \(posting.location)\n\(posting.postedDate)"
            content.secondaryTextProperties.numberOfLines = 2
            cell.contentConfiguration = content
            cell.accessoryType = .disclosureIndicator
            return cell
        }

        func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
            tableView.deselectRow(at: indexPath, animated: true)
            parent.onSelect(parent.postings[indexPath.row])
        }
    }
}
