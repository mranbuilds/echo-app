# Echo - iOS App Project

I've created the foundational source files for the iOS version of Echo based on your technical roadmap. The app uses `AVAudioEngine` for low-latency voice recording, instant playback, and real-time echo/delay effects. It features a modern, dark-mode SwiftUI interface with a responsive hold-to-record gesture.

## Project Files

* `EchoApp.swift`: The main application entry point.
* `ContentView.swift`: The UI built with SwiftUI. It includes a glowing record button and interactive sliders for customizing the delay effect.
* `AudioEngineManager.swift`: The core audio routing engine. It configures the `AVAudioSession`, sets up the `AVAudioEngine` node graph (Microphone -> Delay -> MainMixer -> Output), and handles in-memory buffering for instant playback.

## How to Run in Xcode

1. Open **Xcode** and select **Create a new Xcode project**.
2. Choose **iOS > App** and click Next.
3. Enter `EchoApp` for the Product Name, and ensure the Interface is set to **SwiftUI** and Language is **Swift**.
4. Save the project anywhere on your computer.
5. Once the project opens, delete the default `ContentView.swift` and `EchoAppApp.swift` (or whatever the main file is named) in the Xcode navigator.
6. Drag and drop the three `.swift` files from this folder (`EchoApp.swift`, `ContentView.swift`, `AudioEngineManager.swift`) into your Xcode project navigator. Ensure "Copy items if needed" is checked.
7. **Important:** Open your project's `Info.plist` (or the Info tab in your target settings) and add the key `Privacy - Microphone Usage Description` (`NSMicrophoneUsageDescription`) with a value like: *"Echo needs microphone access to record and playback your voice."*
8. Connect your iPhone and hit **Run** (Cmd+R). Note: For the best acoustic experience and to prevent hardware echo loop, it is recommended to test on a physical device, preferably with headphones if you increase the speaker volume.
