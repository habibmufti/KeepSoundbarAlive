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
                    .fill(statusColor)
                    .frame(width: 8, height: 8)
                Text(statusText)
                    .foregroundColor(.secondary)
                Spacer()
            }
            .padding(.horizontal)
            
            // Toggle
            Toggle("Keep Soundbar Active", isOn: $appState.isEnabled)
                .toggleStyle(.switch)
                .padding(.horizontal)
            
            Divider()
            
            // Target Device Picker
            VStack(alignment: .leading, spacing: 8) {
                Text("Target Audio Device")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Picker("Device", selection: Binding(
                    get: { appState.deviceMonitor.targetDeviceUID ?? "" },
                    set: { newValue in
                        appState.deviceMonitor.targetDeviceUID = newValue.isEmpty ? nil : newValue
                        appState.updatePlaybackState()
                    }
                )) {
                    Text("Any Device (Always Active)")
                        .tag("")
                    Divider()
                    ForEach(appState.deviceMonitor.outputDevices) { device in
                        Text(device.name).tag(device.uid)
                    }
                }
                .labelsHidden()
                
                if let targetName = appState.deviceMonitor.targetDeviceName {
                    HStack(spacing: 4) {
                        Image(systemName: appState.deviceMonitor.isTargetDeviceConnected
                              ? "checkmark.circle.fill" : "xmark.circle.fill")
                            .foregroundColor(appState.deviceMonitor.isTargetDeviceConnected ? .green : .red)
                            .font(.caption)
                        Text(appState.deviceMonitor.isTargetDeviceConnected
                             ? "\(targetName) connected"
                             : "\(targetName) disconnected")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                } else if let uid = appState.deviceMonitor.targetDeviceUID, !uid.isEmpty {
                    HStack(spacing: 4) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.red)
                            .font(.caption)
                        Text("Saved device not found")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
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
    
    private var statusColor: Color {
        if !appState.isEnabled {
            return .gray
        }
        return appState.deviceMonitor.isTargetDeviceConnected ? .green : .orange
    }
    
    private var statusText: String {
        if !appState.isEnabled {
            return "Inactive"
        }
        if !appState.deviceMonitor.isTargetDeviceConnected {
            return "Waiting for device..."
        }
        return "Active"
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
