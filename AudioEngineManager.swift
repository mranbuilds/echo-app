import Foundation
import AVFoundation

class AudioEngineManager: ObservableObject {
    private let engine = AVAudioEngine()
    private let delayNode = AVAudioUnitDelay()
    private var activePlayers: [AVAudioPlayerNode] = []
    
    @Published var isRecording = false
    @Published var permissionGranted = false
    
    // Effects
    @Published var delayEnabled: Bool = false {
        didSet { updateEffects() }
    }
    @Published var delayTime: TimeInterval = 0.5 {
        didSet { updateEffects() }
    }
    @Published var feedback: Float = 50.0 {
        didSet { updateEffects() }
    }
    
    // In-memory audio buffers
    private var recordedBuffers: [AVAudioPCMBuffer] = []
    private var recordingQueue = DispatchQueue(label: "com.echo.recording")
    
    init() {
        setupSession()
        setupEngine()
    }
    
    private func setupSession() {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playAndRecord, options: [.defaultToSpeaker, .allowBluetooth, .mixWithOthers])
            session.requestRecordPermission { [weak self] granted in
                DispatchQueue.main.async {
                    self?.permissionGranted = granted
                }
            }
        } catch {
            print("Session setup failed: \(error)")
        }
    }
    
    private func setupEngine() {
        // Enable VoiceProcessing for acoustic echo cancellation
        do {
            try engine.inputNode.setVoiceProcessingEnabled(true)
        } catch {
            print("VoiceProcessing not enabled: \(error)")
        }
        
        let format = engine.inputNode.outputFormat(forBus: 0)
        
        // Attach nodes
        engine.attach(delayNode)
        
        // Real-time monitoring routing: Input -> Delay -> MainMixer
        engine.connect(engine.inputNode, to: delayNode, format: format)
        engine.connect(delayNode, to: engine.mainMixerNode, format: format)
        
        updateEffects()
        
        do {
            try engine.start()
        } catch {
            print("Engine failed to start: \(error)")
        }
    }
    
    private func updateEffects() {
        delayNode.delayTime = delayTime
        delayNode.feedback = feedback
        delayNode.wetDryMix = delayEnabled ? 50.0 : 0.0
    }
    
    func startRecording() {
        guard permissionGranted else { return }
        recordingQueue.async {
            self.recordedBuffers.removeAll()
            
            let format = self.engine.inputNode.outputFormat(forBus: 0)
            
            self.engine.inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, time in
                guard let self = self else { return }
                if let copy = self.copyBuffer(buffer) {
                    self.recordingQueue.async {
                        self.recordedBuffers.append(copy)
                    }
                }
            }
            
            DispatchQueue.main.async {
                self.isRecording = true
            }
        }
    }
    
    func stopRecordingAndPlay() {
        engine.inputNode.removeTap(onBus: 0)
        
        DispatchQueue.main.async {
            self.isRecording = false
        }
        
        recordingQueue.async {
            let buffersToPlay = self.recordedBuffers
            DispatchQueue.main.async {
                self.play(buffers: buffersToPlay)
            }
        }
    }
    
    private func play(buffers: [AVAudioPCMBuffer]) {
        guard !buffers.isEmpty else { return }
        
        let player = AVAudioPlayerNode()
        engine.attach(player)
        
        // Connect player to delay node so recorded playback also gets the effect
        let format = buffers[0].format
        engine.connect(player, to: delayNode, format: format)
        
        for buffer in buffers {
            player.scheduleBuffer(buffer, at: nil, options: [], completionHandler: nil)
        }
        
        activePlayers.append(player)
        player.play()
    }
    
    private func copyBuffer(_ buffer: AVAudioPCMBuffer) -> AVAudioPCMBuffer? {
        guard let copy = AVAudioPCMBuffer(pcmFormat: buffer.format, frameCapacity: buffer.frameCapacity) else { return nil }
        copy.frameLength = buffer.frameLength
        
        for channel in 0..<Int(buffer.format.channelCount) {
            if let src = buffer.floatChannelData?[channel], let dst = copy.floatChannelData?[channel] {
                memcpy(dst, src, Int(buffer.frameLength) * MemoryLayout<Float>.size)
            }
        }
        return copy
    }
}
