//
//  Constants.swift
//  VoiceNineteen
//
//  App-wide constants
//

import Foundation

enum AppConstants {
    // API
    static let baseURL = "https://api.voicenineteen.com" // TODO: Replace with your API
    static let apiVersion = "v1"

    // StoreKit Product IDs
    enum ProductIDs {
        static let weekly = "com.voicenineteen.weekly"
        static let monthly = "com.voicenineteen.monthly"
        static let yearly = "com.voicenineteen.yearly"
    }

    // User Defaults Keys
    enum UserDefaultsKeys {
        static let hasCompletedOnboarding = "hasCompletedOnboarding"
        static let hasPremium = "hasPremium"
        static let authToken = "authToken"
        static let currentUser = "currentUser"
    }

    // Recording
    enum Recording {
        static let maxDuration: TimeInterval = 180 // 3 minutes
        static let minDuration: TimeInterval = 3 // 3 seconds
        static let sampleRate = 44100
    }

    // UI
    enum UI {
        static let cornerRadius: CGFloat = 16
        static let standardPadding: CGFloat = 16
        static let largePadding: CGFloat = 32
    }
}
