import SwiftUI

@main
struct KeepSoundbarAliveApp: App {
    @StateObject private var appState = AppState()
    
    var body: some Scene {
        MenuBarExtra {
            MenuBarView()
                .environmentObject(appState)
        } label: {
            Image(systemName: appState.isEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill")
        }
        .menuBarExtraStyle(.window)
    }
}

class AppState: ObservableObject {
    @Published var isEnabled: Bool {
        didSet {
            UserDefaults.standard.set(isEnabled, forKey: "isEnabled")
            if isEnabled {
                audioPlayer.startPlayback()
            } else {
                audioPlayer.stopPlayback()
            }
        }
    }
    
    @Published var intervalSeconds: Double {
        didSet {
            UserDefaults.standard.set(intervalSeconds, forKey: "intervalSeconds")
            if isEnabled {
                audioPlayer.updateInterval(intervalSeconds)
            }
        }
    }
    
    let audioPlayer = AudioPlayer()
    
    init() {
        self.isEnabled = UserDefaults.standard.object(forKey: "isEnabled") as? Bool ?? true
        self.intervalSeconds = UserDefaults.standard.object(forKey: "intervalSeconds") as? Double ?? 60.0
        
        if isEnabled {
            audioPlayer.startPlayback()
        }
    }
}
