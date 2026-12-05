import AVFoundation
import Foundation

/// Generates a soft ambient drone entirely in code — no audio files.
/// A few detuned sine voices (A2, E3, A3, C#4, E4) slowly swell in and out
/// on very slow LFOs, mixed through a gain node for fade in/out.
///
/// The render block runs on the audio real-time thread, so it only does
/// plain math on locals and a sample counter — no locks, no allocations.
final class AmbientSoundEngine: ObservableObject {
    @Published private(set) var isRunning = false

    private var engine: AVAudioEngine?
    private var gainNode: AVAudioMixerNode?
    private var fadeTimer: DispatchSourceTimer?
    private var sampleCount: Int64 = 0

    /// Starts the drone with a 3-second fade-in. Does nothing if already running.
    func start() {
        guard engine == nil else { return }

        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)
        } catch {
            // Audio session failure is not fatal; the engine may still run.
        }

        let format = AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 2)!
        let sampleRate = format.sampleRate
        sampleCount = 0

        let sourceNode = AVAudioSourceNode(format: format) { [weak self] _, _, frameCount, audioBufferList -> OSStatus in
            guard let self = self else { return noErr }
            let buffers = UnsafeMutableAudioBufferListPointer(audioBufferList)
            for frame in 0..<Int(frameCount) {
                let t = Double(self.sampleCount) / sampleRate
                self.sampleCount += 1

                // Very slow swells so the sound breathes.
                let lfo1 = 0.5 + 0.5 * sin(2 * .pi * 0.05 * t)
                let lfo2 = 0.5 + 0.5 * sin(2 * .pi * 0.07 * t + 1.3)
                let lfo3 = 0.5 + 0.5 * sin(2 * .pi * 0.04 * t + 2.1)
                let lfo4 = 0.5 + 0.5 * sin(2 * .pi * 0.09 * t + 0.7)

                var sample = 0.0
                sample += 0.30 * lfo1 * sin(2 * .pi * 110.00 * t) // A2
                sample += 0.22 * lfo2 * sin(2 * .pi * 164.81 * t) // E3
                sample += 0.16 * lfo3 * sin(2 * .pi * 220.00 * t) // A3
                sample += 0.10 * lfo4 * sin(2 * .pi * 277.18 * t) // C#4
                sample += 0.07 * sin(2 * .pi * 329.63 * t)        // E4

                // Soft-clip so the mix never crackles.
                sample = tanh(sample)
                let value = Float(sample * 0.45)

                for buffer in buffers {
                    let pointer = UnsafeMutableBufferPointer<Float>(buffer)
                    pointer[frame] = value
                }
            }
            return noErr
        }

        let gain = AVAudioMixerNode()
        gain.outputVolume = 0

        let engine = AVAudioEngine()
        engine.attach(sourceNode)
        engine.attach(gain)
        engine.connect(sourceNode, to: gain, format: format)
        engine.connect(gain, to: engine.mainMixerNode, format: format)

        do {
            try engine.start()
        } catch {
            return
        }

        self.engine = engine
        self.gainNode = gain
        isRunning = true
        fade(to: 1.0, duration: 3.0)
    }

    /// Stops the drone with a 3-second fade-out, then shuts the engine down.
    func stop() {
        guard engine != nil else { return }
        fade(to: 0.0, duration: 3.0) { [weak self] in
            self?.shutdown()
        }
    }

    /// Stops immediately with no fade (used when the view disappears).
    func stopImmediate() {
        fadeTimer?.cancel()
        fadeTimer = nil
        shutdown()
    }

    private func shutdown() {
        engine?.stop()
        engine = nil
        gainNode = nil
        isRunning = false
        do {
            try AVAudioSession.sharedInstance().setActive(
                false,
                options: .notifyOthersOnDeactivation
            )
        } catch {
            // Nothing to do.
        }
    }

    /// Ramps the gain node's volume to `target` over `duration` seconds.
    private func fade(to target: Float, duration: TimeInterval, completion: (() -> Void)? = nil) {
        fadeTimer?.cancel()
        guard let gain = gainNode else {
            completion?()
            return
        }
        let steps = max(1, Int(duration * 30))
        let startVolume = gain.outputVolume
        let delta = (target - startVolume) / Float(steps)
        var step = 0
        let timer = DispatchSource.makeTimerSource(queue: .main)
        timer.schedule(deadline: .now(), repeating: 1.0 / 30.0)
        timer.setEventHandler { [weak self] in
            step += 1
            if step >= steps {
                timer.cancel()
                gain.outputVolume = target
                self?.fadeTimer = nil
                completion?()
            } else {
                gain.outputVolume = startVolume + delta * Float(step)
            }
        }
        fadeTimer = timer
        timer.resume()
    }
}
