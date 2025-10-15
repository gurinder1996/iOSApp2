//
//  ProgressSummaryView.swift
//  iOSApp2
//
//  Created by Gurinder Saini on 2025-10-14
//
//  This view displays the user's progress and the reward they've earned.
//

import SwiftUI

struct ProgressSummaryView: View {
    let store: HuntStore
    @State private var navigateToSubmit = false

    var body: some View {
        // I'm calling the helper functions in my HuntStore to get the stats and reward.
        let (found, total) = store.stats()
        let tier = store.rewardTier()

        VStack(spacing: 20) {
            Text("Your Progress").font(.largeTitle.bold())
            Text("Found \(found) of \(total) items").font(.title2)

            // The switch statement displays a different message for each reward tier.
            switch tier {
            case .none:
                Label("Find 5 items to earn 10% off", systemImage: "tag")
            case .tenPercent:
                Label("10% discount unlocked! Find 2 more for 20%", systemImage: "tag.fill").foregroundColor(.green)
            case .twentyPercent:
                Label("20% discount unlocked!", systemImage: "tag.fill").foregroundColor(.green)
            case .twentyPercentPlusGrandPrize:
                Label("20% + Grand Prize Entry!", systemImage: "crown.fill").foregroundColor(.yellow)
            }

            Button("Submit Results") {
                navigateToSubmit = true
            }
            .buttonStyle(.borderedProminent)
            .disabled(found == 0)

            Spacer()
        }
        .padding()
        .navigationTitle("Progress")
        .navigationDestination(isPresented: $navigateToSubmit) {
            SubmissionView(store: store)
        }
    }
}
