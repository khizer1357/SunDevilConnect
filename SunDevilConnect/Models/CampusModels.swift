//
//  CampusModels.swift
//  SunDevilConnect
//
//  Created by Ahmed Saniad Meftah on 3/9/26.
//

import CoreLocation
import Foundation

struct InternshipPosting: Identifiable, Hashable {
    let id: String
    let title: String
    let company: String
    let location: String
    let summary: String
    let applicationURL: URL
    let postedDate: String
    let sourceName: String
    var isSaved: Bool

    init(
        id: String,
        title: String,
        company: String,
        location: String,
        summary: String,
        applicationURL: URL,
        postedDate: String,
        sourceName: String = "",
        isSaved: Bool = false
    ) {
        self.id = id
        self.title = title
        self.company = company
        self.location = location
        self.summary = summary
        self.applicationURL = applicationURL
        self.postedDate = postedDate
        self.sourceName = sourceName
        self.isSaved = isSaved
    }
}

struct CampusLocationOption: Identifiable, Hashable {
    var id: String { name }

    let name: String
    let query: String
}

struct CampusEvent: Identifiable, Hashable {
    let id: UUID
    let title: String
    let locationName: String
    let locationQuery: String
    let dateText: String
    let summary: String

    init(
        id: UUID = UUID(),
        title: String,
        locationName: String,
        locationQuery: String,
        dateText: String,
        summary: String
    ) {
        self.id = id
        self.title = title
        self.locationName = locationName
        self.locationQuery = locationQuery
        self.dateText = dateText
        self.summary = summary
    }
}

struct FoodSpot: Identifiable, Hashable {
    let id: UUID
    let name: String
    let category: String
    let locationName: String
    let locationQuery: String
    let detailText: String

    init(
        id: UUID = UUID(),
        name: String,
        category: String,
        locationName: String,
        locationQuery: String,
        detailText: String
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.locationName = locationName
        self.locationQuery = locationQuery
        self.detailText = detailText
    }
}

enum MapPinKind: String, Hashable {
    case studySession
    case event
    case food
}

struct MapPinItem: Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let latitude: Double
    let longitude: Double
    let kind: MapPinKind

    init(
        id: String,
        title: String,
        subtitle: String,
        latitude: Double,
        longitude: Double,
        kind: MapPinKind
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.latitude = latitude
        self.longitude = longitude
        self.kind = kind
    }

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

struct LocationDescriptor: Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let query: String
    let kind: MapPinKind
}

struct HomeSummaryCard: Identifiable {
    let id = UUID()
    let title: String
    let value: String
    let subtitle: String
}
