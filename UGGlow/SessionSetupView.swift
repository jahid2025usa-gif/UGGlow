import SwiftUI

/// Session setup screen: length, strobe speed, brightness, instructions,
/// and the Start button.
struct SessionSetupView: View {
    @State private var settings = SessionSettings()
    @State private var showSession = false
    @State private var showSafety = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 26) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("UG Glow")
                            .font(.largeTitle)
                            .bold()
                            .foregroundColor(Theme.accent)
                        Text("Close your eyes. Let the light do the rest.")
                            .foregroundColor(.secondary)
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Session length")
                            .font(.headline)
                        HStack(spacing: 10) {
                            ForEach(SessionSettings.durations, id: \.self) { minutes in
                                OptionChip(
                                    title: "\(minutes) min",
                                    isSelected: settings.durationMinutes == minutes
                                ) {
                                    settings.durationMinutes = minutes
                                }
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Strobe speed")
                            .font(.headline)
                        HStack(spacing: 10) {
                            ForEach(SessionSettings.frequencies, id: \.self) { hz in
                                OptionChip(
                                    title: "\(Int(hz)) Hz",
                                    isSelected: settings.frequencyHz == hz
                                ) {
                                    settings.frequencyHz = hz
                                }
                            }
                        }
                        Text("Lower is slower, higher is faster.")
                            .font(.footnote)
                            .foregroundColor(.secondary)
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Brightness")
                            .font(.headline)
                        HStack {
                            Slider(value: $settings.brightness, in: 0.1...1.0)
                                .accentColor(Theme.accent)
                            Text("\(Int(settings.brightness * 100))%")
                                .font(.subheadline)
                                .frame(width: 44, alignment: .trailing)
                        }
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("How to use it")
                            .font(.headline)
                        VStack(alignment: .leading, spacing: 8) {
                            Text("1. Lie down somewhere comfortable.")
                            Text("2. Put on headphones.")
                            Text("3. Close your eyes.")
                            Text("4. Hold the phone so the flashlight points at your closed eyes.")
                            Text("5. Press Start and relax.")
                        }
                        .font(.body)
                    }

                    Button(action: { showSession = true }) {
                        Text("Start session")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Theme.accent)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }

                    Button(action: { showSafety = true }) {
                        Text("Safety information")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .center)

                    Text("Free. No account. No internet needed.")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                }
                .padding()
            }
            .background(Theme.background.ignoresSafeArea())
            .navigationBarHidden(true)
            .sheet(isPresented: $showSession) {
                SessionView(settings: settings)
            }
            .sheet(isPresented: $showSafety) {
                SafetyGateView(onAccept: { showSafety = false })
            }
        }
        .navigationViewStyle(.stackNavigationViewStyle())
    }
}

/// Round selectable chip used for the length and speed pickers.
private struct OptionChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .bold()
                .padding(.vertical, 10)
                .padding(.horizontal, 16)
                .background(isSelected ? Theme.accent : Theme.card)
                .foregroundColor(.white)
                .cornerRadius(20)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(isSelected ? Color.clear : Theme.cardBorder, lineWidth: 1)
                )
        }
    }
}
