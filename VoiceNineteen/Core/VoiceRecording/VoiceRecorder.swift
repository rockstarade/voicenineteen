//
//  VoiceRecorder.swift
//  VoiceNineteen
//
//  Voice recording using AVFoundation
//

import Foundation
import AVFoundation
import SwiftUI

class VoiceRecorder: NSObject, ObservableObject {
    @Published var isRecording = false
    @Published var recordings: [Recording] = []
    @Published var recordingTime: TimeInterval = 0

    private var audioRecorder: AVAudioRecorder?
    private var audioPlayer: AVAudioPlayer?
    private var timer: Timer?

    override init() {
        super.init()
        setupAudioSession()
    }

    private func setupAudioSession() {
        let audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession.setCategory(.playAndRecord, mode: .default)
            try audioSession.setActive(true)
        } catch {
            print("Failed to set up audio session: \\(error)")
        }
    }

    func requestPermission() async -> Bool {
        await withCheckedContinuation { continuation in
            AVAudioSession.sharedInstance().requestRecordPermission { granted in
                continuation.resume(returning: granted)
            }
        }
    }

    func startRecording() {
        let filename = getDocumentsDirectory().appendingPathComponent("recording-\\(UUID().uuidString).m4a")

        let settings = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 44100,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]

        do {
            audioRecorder = try AVAudioRecorder(url: filename, settings: settings)
            audioRecorder?.delegate = self
            audioRecorder?.record()

            isRecording = true
            recordingTime = 0

            // Start timer
            timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
                guard let self = self else { return }
                self.recordingTime = self.audioRecorder?.currentTime ?? 0
            }

        } catch {
            print("Could not start recording: \\(error)")
        }
    }

    func stopRecording() -> Recording? {
        guard let recorder = audioRecorder else { return nil }

        recorder.stop()
        isRecording = false
        timer?.invalidate()
        timer = nil

        let recording = Recording(
            id: UUID().uuidString,
            url: recorder.url,
            duration: recordingTime,
            createdAt: Date()
        )

        recordings.append(recording)
        return recording
    }

    func playRecording(_ recording: Recording) {
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: recording.url)
            audioPlayer?.play()
        } catch {
            print("Could not play recording: \\(error)")
        }
    }

    func stopPlayback() {
        audioPlayer?.stop()
    }

    func deleteRecording(_ recording: Recording) {
        // Delete file
        try? FileManager.default.removeItem(at: recording.url)

        // Remove from array
        recordings.removeAll { $0.id == recording.id }
    }

    private func getDocumentsDirectory() -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
}

extension VoiceRecorder: AVAudioRecorderDelegate {
    func audioRecorderDidFinishRecording(_ recorder: AVAudioRecorder, successfully flag: Bool) {
        if !flag {
            print("Recording failed")
        }
    }
}
