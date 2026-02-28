import CoreAudio
import Foundation

struct AudioDevice: Identifiable, Hashable {
    let id: AudioDeviceID
    let uid: String
    let name: String
    let isOutput: Bool
}

class AudioDeviceMonitor: ObservableObject {
    @Published var outputDevices: [AudioDevice] = []
    @Published var isTargetDeviceConnected: Bool = false
    
    /// The UID of the target device to monitor. When set, playback only happens if this device is connected.
    @Published var targetDeviceUID: String? {
        didSet {
            if let uid = targetDeviceUID {
                UserDefaults.standard.set(uid, forKey: "targetDeviceUID")
            } else {
                UserDefaults.standard.removeObject(forKey: "targetDeviceUID")
            }
            updateTargetDeviceStatus()
        }
    }
    
    var onTargetDeviceConnectionChanged: ((Bool) -> Void)?
    
    private var listenerBlock: AudioObjectPropertyListenerBlock?
    
    init() {
        self.targetDeviceUID = UserDefaults.standard.string(forKey: "targetDeviceUID")
        refreshDevices()
        startMonitoring()
    }
    
    deinit {
        stopMonitoring()
    }
    
    // MARK: - Device Enumeration
    
    func refreshDevices() {
        outputDevices = getAllOutputDevices()
        updateTargetDeviceStatus()
    }
    
    private func getAllOutputDevices() -> [AudioDevice] {
        var propertyAddress = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDevices,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        
        var dataSize: UInt32 = 0
        var status = AudioObjectGetPropertyDataSize(
            AudioObjectID(kAudioObjectSystemObject),
            &propertyAddress,
            0, nil,
            &dataSize
        )
        
        guard status == noErr else {
            print("Error getting audio devices size: \(status)")
            return []
        }
        
        let deviceCount = Int(dataSize) / MemoryLayout<AudioDeviceID>.size
        var deviceIDs = [AudioDeviceID](repeating: 0, count: deviceCount)
        
        status = AudioObjectGetPropertyData(
            AudioObjectID(kAudioObjectSystemObject),
            &propertyAddress,
            0, nil,
            &dataSize,
            &deviceIDs
        )
        
        guard status == noErr else {
            print("Error getting audio devices: \(status)")
            return []
        }
        
        return deviceIDs.compactMap { deviceID in
            guard hasOutputStreams(deviceID: deviceID) else { return nil }
            guard let name = getDeviceName(deviceID: deviceID) else { return nil }
            guard let uid = getDeviceUID(deviceID: deviceID) else { return nil }
            
            return AudioDevice(id: deviceID, uid: uid, name: name, isOutput: true)
        }
    }
    
    private func hasOutputStreams(deviceID: AudioDeviceID) -> Bool {
        var propertyAddress = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyStreamConfiguration,
            mScope: kAudioDevicePropertyScopeOutput,
            mElement: kAudioObjectPropertyElementMain
        )
        
        var dataSize: UInt32 = 0
        let status = AudioObjectGetPropertyDataSize(deviceID, &propertyAddress, 0, nil, &dataSize)
        guard status == noErr, dataSize > 0 else { return false }
        
        let bufferListPointer = UnsafeMutablePointer<AudioBufferList>.allocate(capacity: 1)
        defer { bufferListPointer.deallocate() }
        
        let getStatus = AudioObjectGetPropertyData(deviceID, &propertyAddress, 0, nil, &dataSize, bufferListPointer)
        guard getStatus == noErr else { return false }
        
        let bufferList = bufferListPointer.pointee
        return bufferList.mNumberBuffers > 0
    }
    
    private func getDeviceName(deviceID: AudioDeviceID) -> String? {
        var propertyAddress = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyDeviceNameCFString,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        
        var name: CFString = "" as CFString
        var dataSize = UInt32(MemoryLayout<CFString>.size)
        
        let status = AudioObjectGetPropertyData(deviceID, &propertyAddress, 0, nil, &dataSize, &name)
        guard status == noErr else { return nil }
        
        return name as String
    }
    
    private func getDeviceUID(deviceID: AudioDeviceID) -> String? {
        var propertyAddress = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyDeviceUID,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        
        var uid: CFString = "" as CFString
        var dataSize = UInt32(MemoryLayout<CFString>.size)
        
        let status = AudioObjectGetPropertyData(deviceID, &propertyAddress, 0, nil, &dataSize, &uid)
        guard status == noErr else { return nil }
        
        return uid as String
    }
    
    // MARK: - Device Monitoring
    
    private func startMonitoring() {
        var propertyAddress = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDevices,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        
        let block: AudioObjectPropertyListenerBlock = { [weak self] _, _ in
            DispatchQueue.main.async {
                self?.refreshDevices()
            }
        }
        self.listenerBlock = block
        
        let status = AudioObjectAddPropertyListenerBlock(
            AudioObjectID(kAudioObjectSystemObject),
            &propertyAddress,
            DispatchQueue.main,
            block
        )
        
        if status != noErr {
            print("Error adding device listener: \(status)")
        }
    }
    
    private func stopMonitoring() {
        guard let block = listenerBlock else { return }
        
        var propertyAddress = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDevices,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        
        AudioObjectRemovePropertyListenerBlock(
            AudioObjectID(kAudioObjectSystemObject),
            &propertyAddress,
            DispatchQueue.main,
            block
        )
        listenerBlock = nil
    }
    
    // MARK: - Target Device Tracking
    
    private func updateTargetDeviceStatus() {
        let previousStatus = isTargetDeviceConnected
        
        guard let targetUID = targetDeviceUID, !targetUID.isEmpty else {
            // No target device set — consider as "always connected" (disabled mode)
            isTargetDeviceConnected = true
            if previousStatus != isTargetDeviceConnected {
                onTargetDeviceConnectionChanged?(isTargetDeviceConnected)
            }
            return
        }
        
        isTargetDeviceConnected = outputDevices.contains { $0.uid == targetUID }
        
        if previousStatus != isTargetDeviceConnected {
            print("Target device \(isTargetDeviceConnected ? "connected" : "disconnected"): \(targetUID)")
            onTargetDeviceConnectionChanged?(isTargetDeviceConnected)
        }
    }
    
    /// Returns the name of the currently selected target device, or nil if none selected.
    var targetDeviceName: String? {
        guard let uid = targetDeviceUID else { return nil }
        return outputDevices.first(where: { $0.uid == uid })?.name
    }
}
