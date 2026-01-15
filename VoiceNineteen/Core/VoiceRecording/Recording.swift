//
//  Recording.swift
//  VoiceNineteen
//
//  Recording model
//

import Foundation

struct Recording: Identifiable, Codable {
    let id: String
    let url: URL
    let duration: TimeInterval
    let createdAt: Date

    var formattedDuration: String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

struct RecordingPrompt: Identifiable {
    let id: Int
    let title: String
    let instruction: String
    let icon: String

    static let prompts = [
        RecordingPrompt(
            id: 1,
            title: "Introduction",
            instruction: "Say hello and introduce yourself. Tell us your name and a bit about yourself.",
            icon: "hand.wave.fill"
        ),
        RecordingPrompt(
            id: 2,
            title: "Read Aloud",
            instruction: "Read the following sentence clearly: 'The quick brown fox jumps over the lazy dog.'",
            icon: "text.book.closed.fill"
        ),
        RecordingPrompt(
            id: 3,
            title: "Conversation",
            instruction: "Tell us about your day. What did you do today? What are you looking forward to?",
            icon: "bubble.left.and.bubble.right.fill"
        )
    ]
}
