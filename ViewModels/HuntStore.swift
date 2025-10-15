//
//  HuntStore.swift
//  iOSApp2
//
//  Created by Gurinder Saini on 2025-10-14
//
//  This is my app's central state manager.
//  Using @Observable makes it the "brain" of the app, handling all the data logic.
//

import Foundation
import SwiftUI
import SwiftData

@Observable
final class HuntStore {
    // I'm not creating the ModelContext here, just receiving it from the environment.
    private(set) var context: ModelContext

    @MainActor
    init(context: ModelContext) {
        self.context = context
        
        // This is the logic to add my 10 London locations to the database,
        // but only on the very first time the app is launched.
        let descriptor = FetchDescriptor<HuntItem>()
        if let count = try? context.fetchCount(descriptor), count == 0 {
            HuntItem.sample.forEach { context.insert($0) }
            try? context.save()
        }
    }

    // A helper function to get all items, sorted by name for the list view.
    func allItems() -> [HuntItem] {
        let descriptor = FetchDescriptor<HuntItem>(
            sortBy: [SortDescriptor(\.businessName, order: .forward)]
        )
        return (try? context.fetch(descriptor)) ?? []
    }

    // This function handles the logic for when a user finds an item and takes a photo.
    // It updates the item's properties and saves the change to the database.
    func markFound(_ item: HuntItem, with image: UIImage) {
        item.isFound = true
        item.photoImage = image
        item.dateFound = Date()
        try? context.save()
    }

    // This function resets an item if the user wants to clear the photo.
    func clearPhoto(_ item: HuntItem) {
        item.photoData = nil
        item.isFound = false
        item.dateFound = nil
        try? context.save()
    }

    // This function calculates the progress for the summary view.
    func stats() -> (found: Int, total: Int) {
        let total = (try? context.fetchCount(FetchDescriptor<HuntItem>())) ?? 0
        let foundPredicate = #Predicate<HuntItem> { $0.isFound }
        let foundDescriptor = FetchDescriptor<HuntItem>(predicate: foundPredicate)
        let found = (try? context.fetchCount(foundDescriptor)) ?? 0
        return (found, total)
    }

    // This function contains the business logic for calculating the reward.
    // Keeping it here makes my views much cleaner.
    func rewardTier() -> RewardTier {
        let s = stats()
        return RewardTier.from(foundCount: s.found, total: s.total)
    }
}
