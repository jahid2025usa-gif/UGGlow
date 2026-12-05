import SwiftUI

/// First screen on launch. Photosensitive epilepsy warning plus the rules
/// for safe use. The user must tap "I understand" before the app can be
/// used. Shown again from the setup screen via the "Safety information"
/// link.
struct SafetyGateView: View {
    var onAccept: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("UG Glow")
                    .font(.largeTitle)
                    .bold()
                    .foregroundColor(Theme.accent)

                Text("Before you start")
                    .font(.title2)
                    .bold()

                VStack(alignment: .leading, spacing: 14) {
                    Text("UG Glow flashes the phone flashlight while your eyes are closed. Flashing lights can trigger seizures.")
                    Text("Do NOT use this app if you have epilepsy, a seizure disorder, or a history of seizures.")
                    Text("Adults only (18+).")
                    Text("Stop right away if you feel dizzy, sick, uncomfortable, or see anything strange.")
                    Text("Never use while driving, walking near traffic, or operating anything.")
                    Text("Use in a safe place, lying down, with your eyes closed.")
                }
                .font(.body)

                Button(action: onAccept) {
                    Text("I understand — Continue")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Theme.accent)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }
                .padding(.top, 8)

                Text("This app is for relaxation only. It is not medical treatment.")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
            .padding()
        }
        .background(Theme.background.ignoresSafeArea())
    }
}
