//
//  ContentView.swift
//  iOSApp2
//
//  Created by Gurinder Saini on 2025-10-14
//
//  This is the root view of my app. It now handles showing a splash
//  screen before initializing the HuntStore and showing the main list.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var context
    @State private var store: HuntStore?
    @State private var isShowingSplash = true // State to control the splash screen

    var body: some View {
        // This ZStack allows for a smooth transition between splash and main content.
        ZStack {
            if isShowingSplash {
                SplashView()
                    .onAppear {
                        // After 2 seconds, hide the splash screen with an animation.
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                            withAnimation {
                                isShowingSplash = false
                            }
                        }
                    }
            } else {
                NavigationStack {
                    // This is the main app content from before.
                    if let store {
                        ItemsListView(store: store)
                            .toolbar {
                                NavigationLink("Progress") {
                                    ProgressSummaryView(store: store)
                                }
                            }
                    } else {
                        // This ProgressView now runs after the splash screen.
                        ProgressView("Loading Hunt...")
                            .task { store = HuntStore(context: context) }
                    }
                }
            }
        }
    }
}

// Preview code updated to match the logic.
#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: HuntItem.self, configurations: config)
    
    return ContentView()
        .modelContainer(container)
}
