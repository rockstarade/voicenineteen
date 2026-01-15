//
//  RecordingViewModel.swift
//  VoiceNineteen
//
//  Recording state management
//

import SwiftUI

class RecordingViewModel: ObservableObject {
    @Published var currentPromptIndex = 0
    @Published var completedPrompts: [Int] = []
    @Published var recordings: [Int: Recording] = [:]
    @Published var hasPermission = false

    let prompts = RecordingPrompt.prompts

    var currentPrompt: RecordingPrompt {
        prompts[currentPromptIndex]
    }

    var progress: Double {
        Double(completedPrompts.count) / Double(prompts.count)
    }

    var isComplete: Bool {
        completedPrompts.count == prompts.count
    }

    func checkPermission() async {
        let granted = await VoiceRecorder().requestPermission()
        await MainActor.run {
            hasPermission = granted
        }
    }

    func completeCurrentPrompt(recording: Recording) {
        completedPrompts.append(currentPrompt.id)
        recordings[currentPrompt.id] = recording

        if currentPromptIndex < prompts.count - 1 {
            currentPromptIndex += 1
        }
    }

    func goBack() {
        if currentPromptIndex > 0 {
            currentPromptIndex -= 1
        }
    }

    func restart() {
        currentPromptIndex = 0
        completedPrompts.removeAll()
        recordings.removeAll()
    }
}
