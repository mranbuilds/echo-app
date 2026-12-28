import SwiftUI

struct ContentView: View {
    @StateObject private var audioManager = AudioEngineManager()
    @State private var isPressed = false
    
    var body: some View {
        ZStack {
            // Background
            Color.black.edgesIgnoringSafeArea(.all)
            
            // Subtle ambient background glow when recording
            if isPressed {
                Circle()
                    .fill(Color.purple.opacity(0.3))
                    .frame(width: 300, height: 300)
                    .blur(radius: 50)
                    .animation(.easeInOut(duration: 0.5), value: isPressed)
            }
            
            VStack(spacing: 50) {
                Text("E C H O")
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .shadow(color: .purple.opacity(0.8), radius: 10, x: 0, y: 0)
                
                Spacer()
                
                // Real-time voice effects controls
                VStack(spacing: 20) {
                    Toggle("Enable Delay Effect", isOn: $audioManager.delayEnabled)
                        .tint(.purple)
                        .foregroundColor(.white)
                    
                    if audioManager.delayEnabled {
                        VStack(alignment: .leading) {
                            Text("Delay Time: \(String(format: "%.1f", audioManager.delayTime))s")
                                .foregroundColor(.gray)
                            Slider(value: $audioManager.delayTime, in: 0.1...2.0)
                                .accentColor(.purple)
                        }
                        
                        VStack(alignment: .leading) {
                            Text("Feedback: \(Int(audioManager.feedback))%")
                                .foregroundColor(.gray)
                            Slider(value: $audioManager.feedback, in: 0...100)
                                .accentColor(.purple)
                        }
                    }
                }
                .padding()
                .background(RoundedRectangle(cornerRadius: 20).fill(Color.white.opacity(0.05)))
                .padding(.horizontal)
                
                Spacer()
                
                // Record Button
                ZStack {
                    Circle()
                        .fill(isPressed ? Color.purple : Color.purple.opacity(0.7))
                        .frame(width: isPressed ? 140 : 120, height: isPressed ? 140 : 120)
                        .shadow(color: .purple.opacity(isPressed ? 0.8 : 0.4), radius: isPressed ? 30 : 15, x: 0, y: 0)
                        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
                    
                    Image(systemName: "mic.fill")
                        .font(.system(size: 50, weight: .bold))
                        .foregroundColor(.white)
                        .scaleEffect(isPressed ? 1.1 : 1.0)
                        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
                }
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { _ in
                            if !isPressed {
                                isPressed = true
                                let impact = UIImpactFeedbackGenerator(style: .medium)
                                impact.impactOccurred()
                                audioManager.startRecording()
                            }
                        }
                        .onEnded { _ in
                            isPressed = false
                            let impact = UIImpactFeedbackGenerator(style: .light)
                            impact.impactOccurred()
                            audioManager.stopRecordingAndPlay()
                        }
                )
                
                Text(isPressed ? "Release to Play" : "Hold to Record")
                    .font(.headline)
                    .foregroundColor(isPressed ? .white : .gray)
                    .animation(.easeInOut, value: isPressed)
                
                Spacer()
            }
        }
        .preferredColorScheme(.dark)
    }
}
