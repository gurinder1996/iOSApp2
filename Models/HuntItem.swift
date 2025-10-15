//
//  HuntItem.swift
//  iOSApp2
//
//  Created by Gurinder Saini on 2025-10-14
//
//  This file contains my main data model for the Scavenger Hunt app.
//  I'm using the @Model macro to set it up for SwiftData
//

import Foundation
import SwiftData
import SwiftUI

/// Stores one scavenger hunt item with a clue and optional captured photo.
@Model
final class HuntItem: Identifiable {
    // I'm using @Attribute(.unique) to ensure every item has a unique ID
    @Attribute(.unique) var id: UUID
    var businessName: String
    var clue: String
    var isFound: Bool
    

    // This keeps large photos out of the main database file so it stays fast.
    @Attribute(.externalStorage) var photoData: Data?
    var dateFound: Date?

    init(id: UUID = UUID(), businessName: String, clue: String, isFound: Bool = false) {
        self.id = id
        self.businessName = businessName
        self.clue = clue
        self.isFound = isFound
        self.photoData = nil
        self.dateFound = nil
    }
    
    // This is a helper computed property to make it easy to work with images.
    // It handles converting the raw 'Data?' into a usable 'UIImage?'.
    // The flatMap part prevents nested optionals (UIImage??)
    var photoImage: UIImage? {
        get { photoData.flatMap { UIImage(data: $0) } }
        set { photoData = newValue?.jpegData(compressionQuality: 0.85) }
    }
}

// This enum holds the business logic for calculating rewards.
// By keeping it separate, my views will stay clean and simple.
enum RewardTier: Equatable, CustomStringConvertible {
    case none
    case tenPercent
    case twentyPercent
    case twentyPercentPlusGrandPrize // For finding all 10 items

    // This static function calculates the reward based on the rules from the assignment.
    static func from(foundCount: Int, total: Int) -> RewardTier {
        switch foundCount {
        case 0..<5:
            return .none
        case 5..<7:
            return .tenPercent
        case 7..<total:
            return .twentyPercent
        default:
            // This handles the case where foundCount equals the total.
            return .twentyPercentPlusGrandPrize
        }
    }
    
    // This provides a user-friendly message for each reward level.
    var description: String {
        switch self {
        case .none: return "No discount yet — keep hunting!"
        case .tenPercent: return "Congrats! You earned a 10% discount code."
        case .twentyPercent: return "Awesome! You earned a 20% discount code."
        case .twentyPercentPlusGrandPrize: return "Perfect score! 20% discount + grand prize entry."
        }
    }
}

// This extension provides the seed data for the 10 London, Ontario locations.
// The HuntStore will use this to populate the database on the first app launch.
extension HuntItem {
    static let sample: [HuntItem] = [
        .init(businessName: "Springbank Park", clue: "Where stories come to life for the little ones."),
        .init(businessName: "Budweiser Gardens", clue: "Find where the Knights defend their ice."),
        .init(businessName: "Museum London", clue: "Look for the art piece that overlooks the river."),
        .init(businessName: "Covent Garden Market", clue: "Near the sound of the market bells, find a famous pig."),
        .init(businessName: "Fanshawe Pioneer Village", clue: "A blacksmith's hammer rests here."),
        .init(businessName: "Victoria Park", clue: "Find the tank that stands guard over downtown peace."),
        .init(businessName: "Labatt Brewery", clue: "Where Canada's favorite beer has its roots."),
        .init(businessName: "Grand Theatre", clue: "Look for the ghost light on the historic stage."),
        .init(businessName: "Eldon House", clue: "In the oldest garden, a sundial tells forgotten time."),
        .init(businessName: "Western University", clue: "At the base of the clock tower, a motto is written in stone.")
    ]
}
