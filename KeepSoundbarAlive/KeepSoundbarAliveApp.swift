import SwiftUI

@main
struct KeepSoundbarAliveApp: App {
    @StateObject private var appState = AppState()
    
    private var menuBarIcon: String {
        if !appState.isEnabled {
            return "speaker.slash.fill"
        }
        if !appState.deviceMonitor.isTargetDeviceConnected {
            return "speaker.badge.exclamationmark.fill"
        }
        return "speaker.wave.2.fill"
    }
    
    var body: some Scene {
        MenuBarExtra {
            MenuBarView()
                .environmentObject(appState)
        } label: {
            Image(systemName: menuBarIcon)
        }
        .menuBarExtraStyle(.window)
    }
}

class AppState: ObservableObject {
    @Published var isEnabled: Bool {
        didSet {
            UserDefaults.standard.set(isEnabled, forKey: "isEnabled")
            updatePlaybackState()
        }
    }
    
    @Published var intervalSeconds: Double {
        didSet {
            UserDefaults.standard.set(intervalSeconds, forKey: "intervalSeconds")
            if isEnabled && deviceMonitor.isTargetDeviceConnected {
                audioPlayer.updateInterval(intervalSeconds)
            }
        }
    }
    
    let audioPlayer = AudioPlayer()
    let deviceMonitor = AudioDeviceMonitor()
    
    init() {
        self.isEnabled = UserDefaults.standard.object(forKey: "isEnabled") as? Bool ?? true
        self.intervalSeconds = UserDefaults.standard.object(forKey: "intervalSeconds") as? Double ?? 60.0
        
        // React to device connection changes
        deviceMonitor.onTargetDeviceConnectionChanged = { [weak self] connected in
            guard let self = self else { return }
            self.objectWillChange.send()
            self.updatePlaybackState()
        }
        
        updatePlaybackState()
    }
    
    func updatePlaybackState() {
        let shouldPlay = isEnabled && deviceMonitor.isTargetDeviceConnected
        if shouldPlay {
            audioPlayer.updateInterval(intervalSeconds)
            audioPlayer.startPlayback()
        } else {
            audioPlayer.stopPlayback()
        }
    }
}
