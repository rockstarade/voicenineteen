//
//  VoiceRecordingView.swift
//  VoiceNineteen
//
//  Main voice recording interface
//

import SwiftUI

struct VoiceRecordingView: View {
    @EnvironmentObject var viewModel: RecordingViewModel
    @StateObject private var voiceRecorder = VoiceRecorder()

    @State private var showPermissionAlert = false

    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 24) {
                // Progress bar
                ProgressSection(progress: viewModel.progress)
                    .padding(.top, 60)
                    .padding(.horizontal, 32)

                Spacer()

                // Recording prompt card
                PromptCard(prompt: viewModel.currentPrompt)
                    .padding(.horizontal, 32)

                // Waveform visualization (placeholder)
                if voiceRecorder.isRecording {
                    WaveformView(amplitude: voiceRecorder.recordingTime)
                        .frame(height: 80)
                        .padding(.horizontal, 32)
                } else {
                    Spacer()
                        .frame(height: 80)
                }

                // Timer
                Text(formatTime(voiceRecorder.recordingTime))
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .monospacedDigit()

                Spacer()

                // Recording controls
                RecordingControls(
                    isRecording: voiceRecorder.isRecording,
                    onRecord: {
                        if !viewModel.hasPermission {
                            showPermissionAlert = true
                            return
                        }
                        voiceRecorder.startRecording()
                    },
                    onStop: {
                        if let recording = voiceRecorder.stopRecording() {
                            viewModel.completeCurrentPrompt(recording: recording)
                        }
                    }
                )
                .padding(.horizontal, 32)
                .padding(.bottom, 48)
            }
        }
        .alert("Microphone Permission Required", isPresented: $showPermissionAlert) {
            Button("Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Please enable microphone access in Settings to record your voice.")
        }
    }

    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        let milliseconds = Int((time.truncatingRemainder(dividingBy: 1)) * 100)
        return String(format: "%02d:%02d.%02d", minutes, seconds, milliseconds)
    }
}

struct ProgressSection: View {
    let progress: Double

    var body: some View {
        VStack(spacing: 12) {
            // Progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Background
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.white.opacity(0.3))

                    // Progress
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.white)
                        .frame(width: geometry.size.width * progress)
                }
            }
            .frame(height: 8)

            // Progress text
            HStack {
                Text("Step \\(Int(progress * 3) + 1) of 3")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.9))
                Spacer()
                Text("\\(Int(progress * 100))% Complete")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.9))
            }
        }
    }
}

struct PromptCard: View {
    let prompt: RecordingPrompt

    var body: some View {
        VStack(spacing: 20) {
            // Icon
            Image(systemName: prompt.icon)
                .font(.system(size: 48))
                .foregroundColor(.white)
                .frame(width: 80, height: 80)
                .background(Color.white.opacity(0.2))
                .clipShape(Circle())

            // Title
            Text(prompt.title)
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.white)

            // Instruction
            Text(prompt.instruction)
                .font(.body)
                .foregroundColor(.white.opacity(0.9))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 16)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
        .background(Color.white.opacity(0.15))
        .cornerRadius(24)
    }
}

struct RecordingControls: View {
    let isRecording: Bool
    let onRecord: () -> Void
    let onStop: () -> Void

    var body: some View {
        HStack(spacing: 32) {
            Spacer()

            // Record/Stop button
            Button(action: isRecording ? onStop : onRecord) {
                ZStack {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 80, height: 80)

                    if isRecording {
                        // Stop icon
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.red)
                            .frame(width: 28, height: 28)
                    } else {
                        // Record icon
                        Circle()
                            .fill(Color.red)
                            .frame(width: 32, height: 32)
                    }
                }
                .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
            }

            Spacer()
        }
    }
}

struct WaveformView: View {
    let amplitude: TimeInterval
    let numberOfBars = 40

    var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<numberOfBars, id: \\.self) { index in
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color.white.opacity(0.7))
                    .frame(width: 3)
                    .frame(height: randomHeight(for: index))
            }
        }
        .animation(.easeInOut(duration: 0.1), value: amplitude)
    }

    private func randomHeight(for index: Int) -> CGFloat {
        let phase = (amplitude * 5) + Double(index) * 0.5
        return CGFloat(20 + abs(sin(phase)) * 60)
    }
}

#Preview {
    VoiceRecordingView()
        .environmentObject(RecordingViewModel())
}
