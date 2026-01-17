import AVFoundation
import Foundation

class AudioPlayer: ObservableObject {
    private var player: AVAudioPlayer?
    private var timer: Timer?
    private var interval: TimeInterval = 60.0
    
    init() {
        setupAudioSession()
        loadAudioFile()
    }
    
    private func setupAudioSession() {
        // macOS doesn't require audio session setup like iOS
    }
    
    private func loadAudioFile() {
        guard let url = Bundle.main.url(forResource: "tone_50hz", withExtension: "wav") else {
            print("Audio file not found in bundle")
            return
        }
        
        do {
            player = try AVAudioPlayer(contentsOf: url)
            player?.volume = 0.5 // 50% volume
            player?.prepareToPlay()
        } catch {
            print("Failed to load audio: \(error)")
        }
    }
    
    func startPlayback() {
        stopPlayback() // Clear any existing timer
        
        // Play immediately
        playTone()
        
        // Schedule timer for interval playback
        timer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] _ in
            self?.playTone()
        }
    }
    
    func stopPlayback() {
        timer?.invalidate()
        timer = nil
        player?.stop()
    }
    
    func updateInterval(_ newInterval: TimeInterval) {
        interval = newInterval
        if timer != nil {
            startPlayback() // Restart with new interval
        }
    }
    
    private func playTone() {
        player?.currentTime = 0
        player?.play()
        print("Playing 50Hz tone at \(Date())")
    }
    
    deinit {
        stopPlayback()
    }
}
