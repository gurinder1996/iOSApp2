//
//  SubmissionView.swift
//  iOSApp2
//
//  Created by Gurinder Saini on 2025-10-14
//
//  This view is a form for the user to enter their name and submit their results.
//

import SwiftUI

struct SubmissionView: View {
    let store: HuntStore
    @State private var participantName = ""
    @State private var isSubmitting = false
    @State private var message: String?

    var body: some View {
        let (found, total) = store.stats()
        let tier = store.rewardTier()

        Form {
            Section("Summary") {
                Text("Found: \(found) / \(total)")
                Text("Reward: \(tier.description)")
            }
            Section("Your Name") {
                TextField("Enter your name", text: $participantName)
            }
            Section {
                Button(isSubmitting ? "Submitting…" : "Submit Now") {
                    // This Task block calls our async submission service.
                    Task { await submit() }
                }
                // The button is disabled if the name is empty or while submitting.
                .disabled(isSubmitting || participantName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            // A section to show the success or failure message from the service.
            if let message {
                Section("Result") {
                    Text(message).foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle("Submit Results")
    }

    // This async function calls the SubmissionService and updates the UI with the result.
    private func submit() async {
        guard !isSubmitting else { return }
        isSubmitting = true
        defer { isSubmitting = false } // This makes sure isSubmitting is reset even if an error happens.

        let items = store.allItems().filter { $0.isFound }
        do {
            try await SubmissionService.submit(name: participantName, found: items, rewardText: store.rewardTier().description)
            message = "Success! Check your email for your discount code."
        } catch {
            message = error.localizedDescription
        }
    }
}
