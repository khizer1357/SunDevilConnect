//
//  FoodSpotsView.swift
//  SunDevilConnect
//
//  Created by Ahmed Saniad Meftah on 3/12/26.
//

import SwiftUI

struct FoodSpotsView: View {
    @StateObject private var viewModel = FoodSpotsViewModel()

    var body: some View {
        NavigationStack {
            List {
                Section("Around Campus") {
                    ForEach(viewModel.foodSpots) { spot in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(spot.name)
                                    .font(.headline)
                                Spacer()
                                Text(spot.category)
                                    .font(.footnote.weight(.semibold))
                                    .foregroundStyle(.green)
                            }

                            Label(spot.locationName, systemImage: "fork.knife")
                                .font(.footnote)
                                .foregroundStyle(.secondary)

                            Text(spot.detailText)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Food Spots")
        }
    }
}
