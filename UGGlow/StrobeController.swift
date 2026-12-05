import AVFoundation
import Foundation

/// Drives the iPhone torch (flashlight) as a strobe at a chosen frequency.
///
/// The torch is toggled on/off by a high-priority dispatch timer running at
/// twice the strobe frequency (one on and one off per cycle, 50% duty
/// cycle). No capture session is needed — the torch can be controlled
/// directly on the video device. On a device without a torch (simulator,
/// iPad) start() simply does nothing and `torchAvailable` is false.
final class StrobeController: ObservableObject {
    @Published private(set) var isRunning = false
    @Published private(set) var torchAvailable = true

    private var device: AVCaptureDevice?
    private var timer: DispatchSourceTimer?
    private var torchIsOn = false
    private var torchLevel: Float = 0.8

    private let queue = DispatchQueue(
        label: "com.ug404.UGGlow.strobe",
        qos: .userInteractive
    )

    /// Starts strobing. Safe to call when already running (restarts).
    func start(frequencyHz: Double, torchLevel: Float) {
        stop()
        guard let device = AVCaptureDevice.default(for: .video),
              device.hasTorch else {
            torchAvailable = false
            return
        }
        torchAvailable = true
        self.device = device
        self.torchLevel = torchLevel

        // One toggle per half period: on, off, on, off...
        let halfPeriod = 1.0 / (frequencyHz * 2.0)
        let timer = DispatchSource.makeTimerSource(queue: queue)
        timer.schedule(
            deadline: .now(),
            repeating: halfPeriod,
            leeway: .nanoseconds(100_000)
        )
        timer.setEventHandler { [weak self] in
            self?.toggleTorch()
        }
        timer.resume()
        self.timer = timer
        isRunning = true
    }

    /// Stops strobing and turns the torch off.
    func stop() {
        timer?.cancel()
        timer = nil
        torchIsOn = false
        isRunning = false
        if let device = device {
            do {
                try device.lockForConfiguration()
                device.torchMode = .off
                device.unlockForConfiguration()
            } catch {
                // Torch already off or device gone; nothing to do.
            }
        }
        device = nil
    }

    private func toggleTorch() {
        guard let device = device else { return }
        torchIsOn.toggle()
        do {
            try device.lockForConfiguration()
            if torchIsOn {
                try device.setTorchModeOn(level: torchLevel)
            } else {
                device.torchMode = .off
            }
            device.unlockForConfiguration()
        } catch {
            // A single missed toggle is harmless; the next one follows.
        }
    }
}
