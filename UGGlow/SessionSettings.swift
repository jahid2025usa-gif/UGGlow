import Foundation

/// Settings for one UG Glow session. Plain value type, passed from the
/// setup screen to the session screen.
struct SessionSettings {
    /// Session length in minutes.
    var durationMinutes: Int = 10
    /// Strobe frequency in hertz (flashes per second).
    var frequencyHz: Double = 10
    /// Torch brightness, 0.1 (dim) to 1.0 (full).
    var brightness: Double = 0.8

    static let durations = [5, 10, 15, 20]
    static let frequencies: [Double] = [8, 10, 12]
}
