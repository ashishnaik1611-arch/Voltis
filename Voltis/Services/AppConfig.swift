import Foundation

/// Central place for app-wide configuration values.
/// Values are injected at build time via Config.xcconfig → Info.plist.
enum AppConfig {
    /// Base URL for the Voltis backend API, e.g. "http://192.168.0.8:8000"
    static let apiBaseURL: String = {
        guard let value = Bundle.main.object(forInfoDictionaryKey: "API_BASE_URL") as? String,
              !value.isEmpty else {
            fatalError("API_BASE_URL is missing from Info.plist. Check Config.xcconfig.")
        }
        return value
    }()
}
