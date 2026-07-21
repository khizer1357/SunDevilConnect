//
//  SunDevilConnectApp.swift
//  SunDevilConnect
//
//  Created by Ahmed Saniad Meftah on 3/9/26.
//

import SwiftData
import SwiftUI

@main
struct SunDevilConnectApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [StudySession.self])
    }
}
