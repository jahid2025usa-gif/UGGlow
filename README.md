# UG Glow

Our own strobe-light relaxation app for iPhone. Close your eyes, point the
flashlight at your closed eyes, and listen to a soft drone while the light
flickers at a steady speed.

This is an original app. It is NOT Lumenate and does not use Lumenate's
name, branding, text, audio, or images.

## Safety first

Flashing lights can trigger seizures. Do NOT use this app if you have
epilepsy, a seizure disorder, or a history of seizures. Adults only (18+).
Stop right away if you feel dizzy, sick, or uncomfortable. Never use while
driving or operating anything. The app shows a safety warning on first
launch and keeps a short warning on the session screen.

## Features (v1)

- Safety gate on first launch (epilepsy warning, 18+, stop-if-dizzy, never while driving)
- Session length: 5 / 10 / 15 / 20 minutes
- Strobe speed: 8 / 10 / 12 Hz
- Brightness slider (torch level)
- iPhone torch strobes at the chosen frequency (`AVCaptureDevice` torch)
- Ambient drone generated in code with `AVAudioEngine` — no audio files
- Countdown timer, big Stop button, screen stays awake during a session
- Gentle 3-second fade-out when the session ends
- No network, no paid dependencies, no analytics

## Build

### On a Mac (Xcode 16+)

1. Open `UGGlow.xcodeproj`.
2. Pick your team in Signing & Capabilities (or leave it and build unsigned from the command line).
3. Run on a real iPhone (the torch does not exist in the Simulator — the app still runs there, sound only).

### Unsigned IPA via GitHub Actions (free)

Push to `main` (or run the workflow by hand). The workflow builds with
`xcodebuild` on a free `macos-latest` runner and uploads
`UGGlow-unsigned.ipa` as an artifact. Sign it with your own certificate
(ESign, AltStore, SideStore, etc.) to install it.

Exact build command the workflow runs:

```sh
xcodebuild -project UGGlow.xcodeproj \
  -target UGGlow \
  -configuration Release \
  -sdk iphoneos \
  -destination 'generic/platform=iOS' \
  -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGN_IDENTITY="" \
  CODE_SIGNING_REQUIRED=NO \
  build
```

## Project layout

- `UGGlow/UGGlowApp.swift` — app entry point
- `UGGlow/ContentView.swift` — shows the safety gate first, then setup
- `UGGlow/SafetyGateView.swift` — first-launch safety warning
- `UGGlow/SessionSetupView.swift` — length / speed / brightness / instructions
- `UGGlow/SessionView.swift` — session screen, countdown, Stop
- `UGGlow/StrobeController.swift` — torch strobe timing
- `UGGlow/AmbientSoundEngine.swift` — generated ambient drone
- `UGGlow/SessionSettings.swift` — session settings model
- `UGGlow/Theme.swift` — black UI + red #ff2d55 accent
- `UGGlow/Info.plist` — app metadata, camera usage text, launch screen
- `UGGlow/Assets.xcassets/` — app icon, accent color, launch background
- `Tools/generate-icons.py` — regenerates the icon PNGs (they are not committed; the workflow runs this step before building, or run it by hand after cloning: `python3 Tools/generate-icons.py`, needs Pillow)
- `.github/workflows/build.yml` — free-runner unsigned IPA build

## Requirements

- iOS 15.0+
- iPhone with a flashlight (torch) for the strobe effect
- Xcode 16+ to build
