import SwiftUI

/// Root view. Shows the safety gate on first launch (until accepted),
/// then the session setup screen.
struct ContentView: View {
    @AppStorage("ugglow.safetyAccepted") private var safetyAccepted = false

    var body: some View {
        Group {
            if safetyAccepted {
                SessionSetupView()
            } else {
                SafetyGateView(onAccept: { safetyAccepted = true })
            }
        }
    }
}
