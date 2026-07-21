//
//  CampusMapView.swift
//  SunDevilConnect
//
//  Created by Ahmed Saniad Meftah on 3/10/26.
//

import MapKit
import SwiftUI

struct CampusMapView: View {
    let items: [MapPinItem]

    var body: some View {
        Map(initialPosition: .userLocation(followsHeading: false, fallback: .automatic)) {
            UserAnnotation()

            ForEach(items) { item in
                Annotation(item.title, coordinate: item.coordinate, anchor: .bottom) {
                    VStack(spacing: 4) {
                        Image(systemName: symbol(for: item.kind))
                            .font(.caption.bold())
                            .foregroundStyle(.white)
                            .padding(8)
                            .background(color(for: item.kind), in: Circle())

                        Text(item.title)
                            .font(.caption2.weight(.semibold))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 3)
                            .background(.thinMaterial, in: Capsule())
                    }
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.primary.opacity(0.08), lineWidth: 1)
        )
    }

    private func symbol(for kind: MapPinKind) -> String {
        switch kind {
        case .studySession:
            return "book.fill"
        case .event:
            return "calendar"
        case .food:
            return "fork.knife"
        }
    }

    private func color(for kind: MapPinKind) -> Color {
        switch kind {
        case .studySession:
            return Color(red: 0.55, green: 0.1, blue: 0.19)
        case .event:
            return .orange
        case .food:
            return .green
        }
    }
}
