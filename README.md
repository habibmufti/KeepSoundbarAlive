# Keep Soundbar Alive

A macOS menu bar app that prevents your soundbar from going idle by periodically playing a low-frequency 50Hz tone.

## Features

- 🔊 Plays a low-frequency 50Hz tone at regular intervals
- ⏱️ Configurable interval (30 seconds - 5 minutes)
- 📍 Convenient menu bar controls
- 💾 Persistent settings

## Requirements

- macOS 13.0 (Ventura) or later
- Xcode 15+ for building from source

## Installation

### Option 1: Download Release

Download the latest `.app` from the [Releases](../../releases) page and move it to your `/Applications` folder.

### Option 2: Build from Source

#### 1. Prerequisites

Make sure Xcode is installed and configured:

```bash
# Check Xcode installation
xcode-select -p

# If not installed, download Xcode from the App Store, then run:
sudo xcode-select -s /Applications/Xcode.app/Contents/Developer
```

#### 2. Clone the Repository

```bash
git clone https://github.com/habibmufti/KeepSoundbarAlive.git
cd KeepSoundbarAlive
```

#### 3. Build

**Option A: Using Xcode GUI**
```bash
open KeepSoundbarAlive.xcodeproj
```
Then click ▶️ Run or press `Cmd+R`

**Option B: Using Command Line**
```bash
xcodebuild -project KeepSoundbarAlive.xcodeproj \
           -scheme KeepSoundbarAlive \
           -configuration Release \
           -derivedDataPath build
```

#### 4. Locate the App

After building, the app will be located at:
```
build/Build/Products/Release/KeepSoundbarAlive.app
```

#### 5. Install

Copy `KeepSoundbarAlive.app` to your `/Applications` folder.

### First Launch (Unsigned App)

Since the app is not signed with an Apple Developer certificate:
1. Right-click on the app
2. Select "Open"
3. Click "Open" in the dialog that appears

## Usage

1. The app appears in the menu bar with a speaker icon
2. Click the icon to open the menu
3. Toggle "Keep Soundbar Alive" to enable/disable
4. Select your preferred playback interval

## How It Works

Many soundbars have an auto-sleep feature that turns them off after a period of inactivity. This app prevents that by periodically playing a low-frequency tone (50Hz) at minimal volume to keep the audio output active.

## Technical Details

| Component | Description |
|-----------|-------------|
| **Audio** | 50Hz sine wave, 2-second duration, minimal volume (1%) |
| **Timer** | Uses `Timer.scheduledTimer` for interval-based playback |
| **Framework** | SwiftUI + AVFoundation |
| **Storage** | UserDefaults for persisting preferences |

## License

MIT License - See [LICENSE](LICENSE) for details.

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.
