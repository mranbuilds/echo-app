# Echo

![Echo: hold to record, release to play back, with an optional delay](demo.gif)

*A drawing that shows how it works, not a screen recording.*

An iPhone app for hearing your own voice back: hold the button to record, release to play.

## Features

- Hold-to-record with haptic feedback
- Instant playback
- Optional delay effect with adjustable delay time and feedback
- Dark SwiftUI interface, built on `AVAudioEngine`

Wear headphones: the microphone is also routed live to the output, which can cause feedback through the speaker.

## Run it

The repository holds the source files, not an Xcode project.

1. In Xcode, create a new **iOS > App** project named `EchoApp`, with **SwiftUI** and **Swift**.
2. Delete the generated app and content view files.
3. Drag in `EchoApp.swift`, `ContentView.swift` and `AudioEngineManager.swift`.
4. Add `NSMicrophoneUsageDescription` in the target's **Info** tab, for example "Echo needs the microphone to record and play back your voice."
5. Run on an iPhone with iOS 15 or later.

## Files

| File | Purpose |
|---|---|
| `EchoApp.swift` | App entry point |
| `ContentView.swift` | Interface and controls |
| `AudioEngineManager.swift` | Audio session, recording, playback and effects |
