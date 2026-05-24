import SwiftUI

struct ProfilePage: View {

    @AppStorage("isDarkMode") private var isDarkMode = false
    @Environment(\.colorScheme) var colorScheme
    @State private var appeared = false
    @State private var showDeleteConfirmation = false
    @State private var showLogoutConfirmation = false

    // Editable profile state
    @State private var fullName = UserCache.shared.fullName
    @State private var username = UserCache.shared.username
    @State private var email = UserCache.shared.email

    // Focus prefs
    @State private var defaultDuration = 25
    @State private var hardcoreDefault = false
    @State private var notificationsEnabled = true
    @State private var soundEnabled = true

    private let durations = [15, 25, 45, 60, 90]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                Spacer().frame(height: 16)

                headerSection

                Spacer().frame(height: 24)

                profileHero

                Spacer().frame(height: 24)

                settingsSection(title: "Account") {
                    SettingsRow(icon: "person.fill", iconColor: VoltisTheme.accentGreen, title: "Full Name", value: fullName, action: nil)
                    SettingsRow(icon: "at", iconColor: VoltisTheme.softGreen, title: "Username", value: "@\(username)", action: nil)
                    SettingsRow(icon: "envelope.fill", iconColor: VoltisTheme.accentGreen, title: "Email", value: email, action: nil)
                }

                Spacer().frame(height: 16)

                settingsSection(title: "Appearance") {
                    HStack {
                        HStack(spacing: 10) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.indigo.opacity(0.15))
                                    .frame(width: 32, height: 32)
                                Image(systemName: isDarkMode ? "moon.fill" : "sun.max.fill")
                                    .font(.system(size: 15))
                                    .foregroundColor(.indigo)
                            }
                            Text(isDarkMode ? "Dark Mode" : "Light Mode")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(VoltisTheme.primaryText(colorScheme))
                        }
                        Spacer()
                        Toggle("", isOn: $isDarkMode)
                            .tint(VoltisTheme.accentGreen)
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 14)
                }

                Spacer().frame(height: 16)

                settingsSection(title: "Focus Preferences") {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            HStack(spacing: 10) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(VoltisTheme.accentGreen.opacity(0.15))
                                        .frame(width: 32, height: 32)
                                    Image(systemName: "timer")
                                        .font(.system(size: 15))
                                        .foregroundColor(VoltisTheme.accentGreen)
                                }
                                Text("Default Duration")
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundColor(VoltisTheme.primaryText(colorScheme))
                            }
                            Spacer()
                            Text("\(defaultDuration) min")
                                .font(.system(size: 13))
                                .foregroundColor(VoltisTheme.secondaryText(colorScheme))
                        }
                        HStack(spacing: 6) {
                            ForEach(durations, id: \.self) { d in
                                Button {
                                    defaultDuration = d
                                } label: {
                                    Text("\(d)m")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundColor(
                                            defaultDuration == d
                                            ? (colorScheme == .dark ? VoltisTheme.deepGreen : .white)
                                            : VoltisTheme.secondaryText(colorScheme)
                                        )
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 8)
                                        .background(
                                            RoundedRectangle(cornerRadius: 8)
                                                .fill(
                                                    defaultDuration == d
                                                    ? VoltisTheme.accentGreen
                                                    : VoltisTheme.surfaceElevated(colorScheme)
                                                )
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 14)

                    Divider().padding(.leading, 18).opacity(0.5)
                    SettingsToggle(icon: "flame.fill", iconColor: .orange, title: "Hardcore by Default", isOn: $hardcoreDefault)
                    Divider().padding(.leading, 60).opacity(0.5)
                    SettingsToggle(icon: "bell.fill", iconColor: .blue, title: "Notifications", isOn: $notificationsEnabled)
                    Divider().padding(.leading, 60).opacity(0.5)
                    SettingsToggle(icon: "speaker.wave.2.fill", iconColor: VoltisTheme.softGreen, title: "Focus Sounds", isOn: $soundEnabled)
                }

                Spacer().frame(height: 16)

                settingsSection(title: "Security") {
                    SettingsRow(icon: "lock.fill", iconColor: .blue, title: "Change Password", value: nil) { }
                }

                Spacer().frame(height: 16)

                settingsSection(title: "Account Actions") {
                    Button {
                        showLogoutConfirmation = true
                    } label: {
                        HStack(spacing: 10) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 8).fill(Color.orange.opacity(0.15)).frame(width: 32, height: 32)
                                Image(systemName: "arrow.right.square.fill").font(.system(size: 15)).foregroundColor(.orange)
                            }
                            Text("Sign Out").font(.system(size: 15, weight: .medium)).foregroundColor(.orange)
                            Spacer()
                        }
                        .padding(.horizontal, 18).padding(.vertical, 14)
                    }
                    .buttonStyle(.plain)

                    Divider().padding(.leading, 60).opacity(0.5)

                    Button {
                        showDeleteConfirmation = true
                    } label: {
                        HStack(spacing: 10) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 8).fill(Color.red.opacity(0.15)).frame(width: 32, height: 32)
                                Image(systemName: "trash.fill").font(.system(size: 15)).foregroundColor(.red)
                            }
                            Text("Delete Account").font(.system(size: 15, weight: .medium)).foregroundColor(.red)
                            Spacer()
                        }
                        .padding(.horizontal, 18).padding(.vertical, 14)
                    }
                    .buttonStyle(.plain)
                }

                Spacer().frame(height: 100)
            }
            .padding(.horizontal, 20)
        }
        .background(VoltisTheme.background(colorScheme).ignoresSafeArea())
        .confirmationDialog("Sign Out?", isPresented: $showLogoutConfirmation) {
            Button("Sign Out", role: .destructive) { logout() }
        }
        .confirmationDialog("Delete Account?", isPresented: $showDeleteConfirmation, titleVisibility: .visible) {
            Button("Delete Account", role: .destructive) { }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This action is irreversible. All your data will be permanently deleted.")
        }
        .onAppear {
            withAnimation(.spring(response: 0.5).delay(0.05)) { appeared = true }
        }
    }

    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text("Profile")
                    .font(.system(size: 26, weight: .black, design: .rounded))
                    .foregroundColor(VoltisTheme.primaryText(colorScheme))
                Text("Manage your account")
                    .font(.system(size: 13))
                    .foregroundColor(VoltisTheme.secondaryText(colorScheme))
            }
            Spacer()
            Image(systemName: "person.circle.fill")
                .font(.system(size: 22, weight: .semibold))
                .foregroundColor(VoltisTheme.accentGreen)
        }
        .opacity(appeared ? 1 : 0)
    }

    private var profileHero: some View {
        ZStack {
            RoundedRectangle(cornerRadius: VoltisTheme.radiusXL)
                .fill(LinearGradient(
                    colors: [VoltisTheme.deepGreen, Color(hex: "#006A64")],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                ))
            Circle().fill(Color.white.opacity(0.04)).frame(width: 200, height: 200).offset(x: 80, y: -30)

            HStack(spacing: 16) {
                ZStack {
                    Circle().fill(Color.white.opacity(0.12)).frame(width: 72, height: 72)
                    Text(String(fullName.prefix(1)).uppercased())
                        .font(.system(size: 28, weight: .black, design: .rounded))
                        .foregroundColor(VoltisTheme.cream)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(fullName.isEmpty ? "User" : fullName)
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(VoltisTheme.cream)
                    Text("@\(username.isEmpty ? "user" : username)")
                        .font(.system(size: 13))
                        .foregroundColor(VoltisTheme.cream.opacity(0.6))
                    HStack(spacing: 12) {
                        Label("Level 8", systemImage: "bolt.fill")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(VoltisTheme.cream.opacity(0.8))
                        Text("🔥 7-day streak")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(VoltisTheme.cream.opacity(0.8))
                    }
                }
                Spacer()
            }
            .padding(24)
        }
        .opacity(appeared ? 1 : 0)
    }

    @ViewBuilder
    private func settingsSection<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title.uppercased())
                .font(.system(size: 11, weight: .semibold))
                .tracking(1.5)
                .foregroundColor(VoltisTheme.secondaryText(colorScheme))
                .padding(.leading, 4)

            VStack(spacing: 0) { content() }
                .background(
                    RoundedRectangle(cornerRadius: VoltisTheme.radiusLG)
                        .fill(VoltisTheme.surface(colorScheme))
                        .overlay(
                            RoundedRectangle(cornerRadius: VoltisTheme.radiusLG)
                                .stroke(VoltisTheme.cardBorder(colorScheme), lineWidth: 1)
                        )
                )
        }
        .opacity(appeared ? 1 : 0)
    }

    private func logout() {
        UserDefaults.standard.removeObject(forKey: "jwt")
        UserCache.shared.clear()
        guard let window = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first?.windows.first else { return }
        window.rootViewController = UIHostingController(rootView: LoginScreen())
        window.makeKeyAndVisible()
    }
}

// MARK: - Reusable Settings Row
struct SettingsRow: View {
    let icon: String
    let iconColor: Color
    let title: String
    var value: String?
    var action: (() -> Void)?

    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        Button { action?() } label: {
            HStack(spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8).fill(iconColor.opacity(0.12)).frame(width: 32, height: 32)
                    Image(systemName: icon).font(.system(size: 15)).foregroundColor(iconColor)
                }
                Text(title)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(VoltisTheme.primaryText(colorScheme))
                Spacer()
                if let value {
                    Text(value).font(.system(size: 13)).foregroundColor(VoltisTheme.secondaryText(colorScheme)).lineLimit(1)
                }
                if action != nil {
                    Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundColor(VoltisTheme.secondaryText(colorScheme).opacity(0.5))
                }
            }
            .padding(.horizontal, 18).padding(.vertical, 14)
        }
        .buttonStyle(.plain)
        .disabled(action == nil)
    }
}

// MARK: - Reusable Settings Toggle
struct SettingsToggle: View {
    let icon: String
    let iconColor: Color
    let title: String
    @Binding var isOn: Bool

    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        HStack(spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 8).fill(iconColor.opacity(0.12)).frame(width: 32, height: 32)
                Image(systemName: icon).font(.system(size: 15)).foregroundColor(iconColor)
            }
            Text(title).font(.system(size: 15, weight: .medium)).foregroundColor(VoltisTheme.primaryText(colorScheme))
            Spacer()
            Toggle("", isOn: $isOn).tint(VoltisTheme.accentGreen)
        }
        .padding(.horizontal, 18).padding(.vertical, 14)
    }
}

#Preview {
    ProfilePage()
}
