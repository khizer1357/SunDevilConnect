//
//  ContentView.swift
//  SunDevilConnect
//
//  Created by Ahmed Saniad Meftah on 3/9/26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }

            StudySessionsView()
                .tabItem {
                    Label("Study", systemImage: "person.3.fill")
                }

            InternshipsView()
                .tabItem {
                    Label("Internships", systemImage: "briefcase.fill")
                }

            EventsView()
                .tabItem {
                    Label("Events", systemImage: "calendar")
                }

            FoodSpotsView()
                .tabItem {
                    Label("Food", systemImage: "fork.knife")
                }
        }
        .tint(Color(red: 0.55, green: 0.1, blue: 0.19))
    }
}
