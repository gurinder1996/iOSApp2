//
//  SubmissionService.swift
//  iOSApp2
//
//  Created by Gurinder Saini on 2025-10-14
//
//  This file simulates a network service for submitting the scavenger hunt results.
//  For this assignment, it doesn't actually connect to the internet.
//

import Foundation

struct SubmissionService {
    // This struct defines the data that would be sent to a real server.
    struct SubmissionPayload: Codable {
        let participantName: String
        let foundItemIDs: [UUID]
        let reward: String
        let timestamp: Date
    }

    // This defines a custom error that can be thrown if the submission "fails".
    enum SubmitError: Error, LocalizedError {
        case serverRejected
        var errorDescription: String? { "The server rejected the submission. Please try again." }
    }
    
    // I'm using `async throws` here
    static func submit(name: String, found: [HuntItem], rewardText: String) async throws {
        let payload = SubmissionPayload(
            participantName: name,
            foundItemIDs: found.map { $0.id },
            reward: rewardText,
            timestamp: Date()
        )

        // This line just pauses for a moment to make it feel like a real network request.
        try await Task.sleep(nanoseconds: 600_000_000) // ~0.6 seconds

        // This simulates an 80% success rate for the submission.
        if Int.random(in: 1...10) <= 8 {
            return // Success!
        } else {
            throw SubmitError.serverRejected // Failure
        }
    }
}
