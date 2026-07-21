import SwiftData
import SwiftUI

struct HomeView: View {
    @Query(sort: \StudySession.startTime, order: .forward) private var studySessions: [StudySession]
    @StateObject private var locationViewModel = LocationViewModel()
    @StateObject private var campusMapViewModel = CampusMapViewModel()

    private let homeViewModel = HomeViewModel()

    var body: some View {
        let mapDescriptors = homeViewModel.mapLocationDescriptors(studySessions: studySessions)
        let mapRefreshID = mapDescriptors.map(\.id).joined(separator: "|")

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header

                    LazyVGrid(
                        columns: [
                            GridItem(.flexible(), spacing: 12),
                            GridItem(.flexible(), spacing: 12)
                        ],
                        spacing: 12
                    ) {
                        ForEach(homeViewModel.summaryCards(studySessions: studySessions)) { card in
                            SummaryCardView(card: card)
                        }
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Campus Map")
                            .font(.title3.bold())
                        Text(locationViewModel.statusText)
                            .font(.footnote)
                            .foregroundStyle(.secondary)

                        if campusMapViewModel.isLoading && campusMapViewModel.items.isEmpty {
                            RoundedRectangle(cornerRadius: 24, style: .continuous)
                                .fill(Color(.secondarySystemGroupedBackground))
                                .frame(height: 280)
                                .overlay {
                                    ProgressView("Getting campus locations...")
                                }
                        } else if campusMapViewModel.items.isEmpty {
                            ContentUnavailableView(
                                "Map points unavailable",
                                systemImage: "map",
                                description: Text("Allow location and check your network connection to resolve campus places.")
                            )
                        } else {
                            CampusMapView(items: campusMapViewModel.items)
                                .frame(height: 280)
                        }
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Today's Study Sessions")
                            .font(.title3.bold())

                        let todaysSessions = homeViewModel.todaysSessions(from: studySessions)
                        if todaysSessions.isEmpty {
                            ContentUnavailableView(
                                "No sessions yet",
                                systemImage: "book.closed",
                                description: Text("Create your first study session in the Study tab.")
                            )
                        } else {
                            ForEach(todaysSessions, id: \.id) { session in
                                SessionPreviewCard(session: session)
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Phase II Work that ive added : ")
                            .font(.headline)

                        HighlightPill(text: "MVVM + SwiftData")
                        HighlightPill(text: "Live internship JSON feed")
                        HighlightPill(text: "MapKit location search")
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationBarHidden(true)
            .task {
                locationViewModel.requestWhenInUseAuthorization()
            }
            .task(id: mapRefreshID) {
                await campusMapViewModel.loadLocations(from: mapDescriptors)
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("SunDevil Connect")
                .font(.largeTitle.bold())
                .foregroundStyle(.white)

            Text("ASU student life companion for study sessions, opportunities, events, and food.")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.9))
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [
                    Color(red: 0.46, green: 0.07, blue: 0.16),
                    Color(red: 0.82, green: 0.45, blue: 0.1)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 28, style: .continuous)
        )
    }
}

private struct SummaryCardView: View {
    let card: HomeSummaryCard

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(card.title)
                .font(.headline)
            Text(card.value)
                .font(.system(size: 28, weight: .bold, design: .rounded))
            Text(card.subtitle)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

private struct SessionPreviewCard: View {
    let session: StudySession

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(session.courseCode)
                    .font(.headline)
                Spacer()
                if session.isFavorite {
                    Image(systemName: "star.fill")
                        .foregroundStyle(.yellow)
                }
            }

            Text(session.topic)
                .font(.subheadline.weight(.semibold))

            Label(session.locationName, systemImage: "mappin.and.ellipse")
                .font(.footnote)
                .foregroundStyle(.secondary)

            Label(session.startTime.formatted(date: .omitted, time: .shortened), systemImage: "clock")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

private struct HighlightPill: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.subheadline.weight(.semibold))
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(
                Capsule(style: .continuous)
                    .fill(Color(red: 0.94, green: 0.89, blue: 0.82))
            )
    }
}
