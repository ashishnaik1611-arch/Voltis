//
//  UserCache.swift
//  Voltis
//

import Foundation

class UserCache {

    static let shared = UserCache()

    private let defaults = UserDefaults.standard
    private let staleDuration: TimeInterval = 5 * 60 // 5 minutes

    // MARK: Read

    var fullName: String  { defaults.string(forKey: "full_name")    ?? "" }
    var username: String  { defaults.string(forKey: "username")      ?? "" }
    var email: String     { defaults.string(forKey: "email")         ?? "" }
    var phoneNumber: String { defaults.string(forKey: "phone_number") ?? "" }
    var jwt: String       { defaults.string(forKey: "jwt")           ?? "" }

    private var lastFetched: Date? {
        get { defaults.object(forKey: "profile_last_fetched") as? Date }
        set { defaults.set(newValue, forKey: "profile_last_fetched") }
    }

    private var isStale: Bool {
        guard let last = lastFetched else { return true }
        return Date().timeIntervalSince(last) > staleDuration
    }

    // MARK: Write

    func save(fullName: String, username: String, email: String, phoneNumber: String) {
        defaults.set(fullName,     forKey: "full_name")
        defaults.set(username,     forKey: "username")
        defaults.set(email,        forKey: "email")
        defaults.set(phoneNumber,  forKey: "phone_number")
        lastFetched = Date()
    }

    func invalidate() {
        lastFetched = nil
    }

    func clear() {
        ["jwt", "full_name", "username", "email", "phone_number", "profile_last_fetched"]
            .forEach { defaults.removeObject(forKey: $0) }
    }

    // MARK: Fetch from backend if stale

    func fetchIfNeeded(completion: (() -> Void)? = nil) {

        guard !email.isEmpty, isStale else {
            completion?()
            return
        }

        guard let url = URL(string: "\(AppConfig.apiBaseURL)/user/profile?email=\(email)") else {
            completion?()
            return
        }

        var request = URLRequest(url: url)
        request.setValue(jwt, forHTTPHeaderField: "Authorization")

        URLSession.shared.dataTask(with: request) { [weak self] data, _, _ in

            guard
                let self,
                let data,
                let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                let user = json["user"] as? [String: Any]
            else {
                completion?()
                return
            }

            DispatchQueue.main.async {
                self.save(
                    fullName:    user["full_name"]    as? String ?? self.fullName,
                    username:    user["username"]     as? String ?? self.username,
                    email:       user["email"]        as? String ?? self.email,
                    phoneNumber: user["phone_number"] as? String ?? self.phoneNumber
                )
                completion?()
            }

        }.resume()
    }
}
