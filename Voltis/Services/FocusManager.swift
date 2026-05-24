import SwiftUI
import FamilyControls
import ManagedSettings
import UserNotifications
import Combine

// MARK: - FocusManager
// Single source of truth for:
//   • Screen Time authorization
//   • Which apps the user wants to block (FamilyActivitySelection)
//   • Activating / deactivating ManagedSettings blocking
//   • The focus session countdown timer (background-safe via Date math)

@MainActor
final class FocusManager: ObservableObject {

    static let shared = FocusManager()
    private init() {
        loadPersistedSelection()
        loadPersistedSession()
        requestNotificationPermission()
    }

    // MARK: - Authorization
    @Published var authorizationStatus: AuthorizationStatus = .notDetermined

    enum AuthorizationStatus {
        case notDetermined, authorized, denied
    }

    func requestAuthorization() async {
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
            authorizationStatus = .authorized
        } catch {
            authorizationStatus = .denied
            print("[FocusManager] Authorization failed: \(error)")
        }
    }

    func syncAuthorizationStatus() {
        switch AuthorizationCenter.shared.authorizationStatus {
        case .approved:
            authorizationStatus = .authorized
        case .denied:
            authorizationStatus = .denied
        default:
            authorizationStatus = .notDetermined
        }
    }

    // MARK: - App Selection (persisted via JSON in UserDefaults)
    @Published var selection = FamilyActivitySelection()

    private let selectionKey = "voltis_blocked_apps_selection"

    var blockedAppCount: Int {
        selection.applicationTokens.count +
        selection.categoryTokens.count +
        selection.webDomainTokens.count
    }

    var hasBlockedApps: Bool { blockedAppCount > 0 }

    func saveSelection(_ newSelection: FamilyActivitySelection) {
        selection = newSelection
        if let data = try? JSONEncoder().encode(newSelection) {
            UserDefaults.standard.set(data, forKey: selectionKey)
        }
    }

    private func loadPersistedSelection() {
        guard let data = UserDefaults.standard.data(forKey: selectionKey),
              let decoded = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data)
        else { return }
        selection = decoded
    }

    // MARK: - ManagedSettings Store
    private let store = ManagedSettingsStore()

    func applyBlocking() {
        // Shield the selected apps — iOS shows a "Screen Time" block screen
        // when the user tries to open any shielded app.
        store.shield.applications = selection.applicationTokens.isEmpty ? nil : selection.applicationTokens
        store.shield.applicationCategories = selection.categoryTokens.isEmpty
            ? nil
            : ShieldSettings.ActivityCategoryPolicy.specific(selection.categoryTokens)
        store.shield.webDomains = selection.webDomainTokens.isEmpty ? nil : selection.webDomainTokens
        print("[FocusManager] Blocking applied: \(blockedAppCount) apps/categories/domains")
    }

    func removeBlocking() {
        store.shield.applications = nil
        store.shield.applicationCategories = nil
        store.shield.webDomains = nil
        print("[FocusManager] Blocking removed")
    }

    // MARK: - Focus Session State
    @Published var isSessionActive = false
    @Published var isHardcoreMode = false
    @Published var secondsRemaining: Int = 0
    @Published var totalSeconds: Int = 0
    @Published var sessionStartDate: Date? = nil

    private var timerCancellable: AnyCancellable?
    private let sessionKey = "voltis_active_session"

    // Computed
    var progress: CGFloat {
        guard totalSeconds > 0 else { return 1 }
        return CGFloat(secondsRemaining) / CGFloat(totalSeconds)
    }

    var timeString: String {
        let m = secondsRemaining / 60
        let s = secondsRemaining % 60
        return String(format: "%02d:%02d", m, s)
    }

    var isSessionComplete: Bool {
        isSessionActive && secondsRemaining <= 0
    }

    // MARK: - Start Session
    func startSession(durationMinutes: Int, hardcoreMode: Bool) {
        guard authorizationStatus == .authorized || !hasBlockedApps else {
            // Still allow timer even without blocked apps
            return
        }

        let seconds = durationMinutes * 60
        totalSeconds = seconds
        secondsRemaining = seconds
        isHardcoreMode = hardcoreMode
        isSessionActive = true
        sessionStartDate = Date()

        persistSession()
        applyBlocking()
        scheduleCompletionNotification(seconds: seconds)
        startTicking()
    }

    // MARK: - End Session (user-initiated)
    func endSession() {
        stopTicking()
        removeBlocking()
        cancelCompletionNotification()
        isSessionActive = false
        isHardcoreMode = false
        secondsRemaining = 0
        totalSeconds = 0
        sessionStartDate = nil
        clearPersistedSession()
    }

    // MARK: - Complete Session (time ran out)
    func completeSession() {
        stopTicking()
        removeBlocking()
        cancelCompletionNotification()
        isSessionActive = false
        sessionStartDate = nil
        clearPersistedSession()
        // XP / streak logic would fire here
    }

    // MARK: - Background-safe ticker
    // Uses Date math so the countdown stays accurate even when the app is backgrounded.
    private func startTicking() {
        stopTicking()
        timerCancellable = Timer
            .publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self, let start = self.sessionStartDate else { return }
                let elapsed = Int(Date().timeIntervalSince(start))
                let remaining = self.totalSeconds - elapsed
                if remaining <= 0 {
                    self.secondsRemaining = 0
                    self.completeSession()
                } else {
                    self.secondsRemaining = remaining
                }
            }
    }

    private func stopTicking() {
        timerCancellable?.cancel()
        timerCancellable = nil
    }

    // MARK: - Persistence (survive app restarts mid-session)
    private struct PersistedSession: Codable {
        let startDate: Date
        let totalSeconds: Int
        let hardcoreMode: Bool
    }

    private func persistSession() {
        guard let start = sessionStartDate else { return }
        let s = PersistedSession(startDate: start, totalSeconds: totalSeconds, hardcoreMode: isHardcoreMode)
        if let data = try? JSONEncoder().encode(s) {
            UserDefaults.standard.set(data, forKey: sessionKey)
        }
    }

    private func loadPersistedSession() {
        guard let data = UserDefaults.standard.data(forKey: sessionKey),
              let s = try? JSONDecoder().decode(PersistedSession.self, from: data)
        else { return }

        let elapsed = Int(Date().timeIntervalSince(s.startDate))
        let remaining = s.totalSeconds - elapsed
        guard remaining > 0 else {
            clearPersistedSession()
            return
        }

        // Restore in-progress session
        totalSeconds = s.totalSeconds
        secondsRemaining = remaining
        isHardcoreMode = s.hardcoreMode
        isSessionActive = true
        sessionStartDate = s.startDate
        applyBlocking()
        startTicking()
        print("[FocusManager] Restored session with \(remaining)s remaining")
    }

    private func clearPersistedSession() {
        UserDefaults.standard.removeObject(forKey: sessionKey)
    }

    // MARK: - Local Notifications
    private let notifID = "voltis.session.complete"

    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }

    private func scheduleCompletionNotification(seconds: Int) {
        cancelCompletionNotification()
        let content = UNMutableNotificationContent()
        content.title = "🎯 Focus Session Complete!"
        content.body = "Amazing work! You crushed your deep work session. Time to collect your XP."
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: TimeInterval(seconds), repeats: false)
        let request = UNNotificationRequest(identifier: notifID, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    private func cancelCompletionNotification() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [notifID])
    }
}
