import SwiftUI

struct MenuBarView: View {
    @EnvironmentObject var appState: AppState
    @State private var showingIntervalPicker = false
    
    let intervalOptions: [(String, Double)] = [
        ("30 sec", 30),
        ("1 min", 60),
        ("2 min", 120),
        ("5 min", 300)
    ]
    
    var body: some View {
        VStack(spacing: 12) {
            // Header
            HStack {
                Image(systemName: "speaker.wave.2.circle.fill")
                    .font(.title2)
                    .foregroundColor(.accentColor)
                Text("Keep Soundbar Alive")
                    .font(.headline)
            }
            .padding(.top, 8)
            
            Divider()
            
            // Status
            HStack {
                Circle()
                    .fill(appState.isEnabled ? Color.green : Color.gray)
                    .frame(width: 8, height: 8)
                Text(appState.isEnabled ? "Active" : "Inactive")
                    .foregroundColor(.secondary)
                Spacer()
            }
            .padding(.horizontal)
            
            // Toggle
            Toggle("Keep Soundbar Active", isOn: $appState.isEnabled)
                .toggleStyle(.switch)
                .padding(.horizontal)
            
            Divider()
            
            // Interval Picker
            VStack(alignment: .leading, spacing: 8) {
                Text("Playback Interval")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Picker("Interval", selection: $appState.intervalSeconds) {
                    ForEach(intervalOptions, id: \.1) { option in
                        Text(option.0).tag(option.1)
                    }
                }
                .pickerStyle(.segmented)
            }
            .padding(.horizontal)
            
            Divider()
            
            // Info
            Text("Plays a 50Hz tone every \(formatInterval(appState.intervalSeconds)) to keep your soundbar active.")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Divider()
            
            // Quit Button
            Button(action: {
                NSApplication.shared.terminate(nil)
            }) {
                HStack {
                    Image(systemName: "power")
                    Text("Quit")
                }
            }
            .buttonStyle(.plain)
            .padding(.bottom, 8)
        }
        .frame(width: 280)
        .padding(.vertical, 4)
    }
    
    func formatInterval(_ seconds: Double) -> String {
        if seconds < 60 {
            return "\(Int(seconds)) seconds"
        } else {
            return "\(Int(seconds / 60)) minute\(seconds >= 120 ? "s" : "")"
        }
    }
}

#Preview {
    MenuBarView()
        .environmentObject(AppState())
}
