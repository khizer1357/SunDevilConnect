//
//  StudySession.swift
//  SunDevilConnect
//
//  Created by Ahmed Saniad Meftah on 3/9/26.
//

import Foundation
import SwiftData

@Model
final class StudySession {
    var id: UUID
    var courseCode: String
    var topic: String
    var locationName: String
    var locationQuery: String
    var startTime: Date
    var durationMinutes: Int
    var participantLimit: Int
    var notes: String
    var isFavorite: Bool

    init(
        id: UUID = UUID(),
        courseCode: String,
        topic: String,
        locationName: String,
        locationQuery: String,
        startTime: Date,
        durationMinutes: Int,
        participantLimit: Int,
        notes: String,
        isFavorite: Bool = false
    ) {
        self.id = id
        self.courseCode = courseCode
        self.topic = topic
        self.locationName = locationName
        self.locationQuery = locationQuery
        self.startTime = startTime
        self.durationMinutes = durationMinutes
        self.participantLimit = participantLimit
        self.notes = notes
        self.isFavorite = isFavorite
    }
}
