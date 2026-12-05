import AVFoundation
import SwiftUI

/// The session screen. Starts the torch strobe and the ambient drone when
/// it appears, shows a countdown, and fades everything out when the time
/// is up or the user taps Stop. The screen stays awake for the whole
/// session.
struct SessionView: View {
    let settings: SessionSettings
    @Environment(\.dismiss) private var dismiss

    @StateObject private var strobe = StrobeController()
    @StateObject private var sound = AmbientSoundEngine()

    @State private var remainingSeconds: Int
    @State private var isRunning = false
    @State private var isFinished = false
    @State private var torchMissing = false
    @State private var pulse = false

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    init(settings: SessionSettings) {
        self.settings = settings
        _remainingSeconds = State(initialValue: settings.durationMinutes * 60)
    }

    private var timeString: String {
        let minutes = remainingSeconds / 60
        let seconds = remainingSeconds % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 30) {
                Text(timeString)
                    .font(.system(size: 64, weight: .thin, design: .rounded))
                    .foregroundColor(.white)
                    .monospacedDigit()

                // Soft glow that breathes at the strobe speed while running.
                Circle()
                    .fill(Theme.accent.opacity(0.18))
                    .frame(width: 180, height: 180)
                    .scaleEffect(pulse ? 1.15 : 0.9)
                    .animation(
                        Animation.easeInOut(duration: 1.0 / settings.frequencyHz)
                            .repeatForever(autoreverses: true),
                        value: pulse
                    )

                Text(isFinished ? "Session complete" : (isRunning ? "Eyes closed. Breathe." : "Get ready"))
                    .font(.title3)
                    .foregroundColor(.secondary)

                Text("Eyes closed. Stop if you feel dizzy or unwell.")
                    .font(.footnote)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)

                if torchMissing {
                    Text("Flashlight not available on this device — sound only.")
                        .font(.footnote)
                        .foregroundColor(.orange)
                }

                Button(action: onMainButton) {
                    Text(isFinished ? "Done" : "Stop")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Theme.accent)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }
                .padding(.horizontal, 24)
            }
            .padding()
        }
        .onAppear(perform: startSession)
        .onDisappear(perform: stopEverything)
        .onReceive(timer) { _ in tick() }
    }

    private func onMainButton() {
        if isFinished {
            dismiss()
        } else {
            endSession()
        }
    }

    private func startSession() {
        UIApplication.shared.isIdleTimerDisabled = true
        torchMissing = !(AVCaptureDevice.default(for: .video)?.hasTorch ?? false)
        strobe.start(
            frequencyHz: settings.frequencyHz,
            torchLevel: Float(settings.brightness)
        )
        sound.start()
        isRunning = true
        pulse = true
    }

    private func tick() {
        guard isRunning, !isFinished else { return }
        if remainingSeconds > 0 {
            remainingSeconds -= 1
        }
        if remainingSeconds == 0 {
            endSession()
        }
    }

    /// Session ended (time up or Stop tapped): torch off, sound fades out.
    private func endSession() {
        isFinished = true
        isRunning = false
        pulse = false
        strobe.stop()
        sound.stop()
        UIApplication.shared.isIdleTimerDisabled = false
    }

    /// View going away: stop everything immediately, torch off for sure.
    private func stopEverything() {
        strobe.stop()
        sound.stopImmediate()
        UIApplication.shared.isIdleTimerDisabled = false
    }
}
