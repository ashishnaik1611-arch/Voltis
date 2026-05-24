import SwiftUI
import FamilyControls
import ManagedSettings

// MARK: - Blocked Apps Page
// Uses FamilyActivityPicker — the real iOS system picker that shows
// the user's actual installed apps, app categories, and web domains.
// No dummy data. No manual lists. Just the real thing.

struct BlockedAppsPage: View {

    @EnvironmentObject var focusManager: FocusManager
    @Environment(\.colorScheme) var colorScheme

    @State private var showPicker = false
    @State private var scheduleEnabled = false
    @State private var startTime = Date()
    @State private var endTime   = Date()
    @State private var appeared  = false
    @State private var showAuthDeniedAlert = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                Spacer().frame(height: 16)

                headerSection

                Spacer().frame(height: 20)

                // Auth gate
                switch focusManager.authorizationStatus {
                case .notDetermined:
                    authRequestCard
                case .denied:
                    authDeniedCard
                case .authorized:
                    authorizedContent
                }

                Spacer().frame(height: 100)
            }
            .padding(.horizontal, 20)
        }
        .background(VoltisTheme.background(colorScheme).ignoresSafeArea())
        // FamilyActivityPicker — shows real apps installed on the device
        .sheet(isPresented: $showPicker) {
            FamilyActivityPickerSheet(
                selection: focusManager.selection,
                onSave: { newSelection in
                    focusManager.saveSelection(newSelection)
                }
            )
        }
        .onAppear {
            focusManager.syncAuthorizationStatus()
            withAnimation(.spring(response: 0.5).delay(0.05)) { appeared = true }
        }
    }

    // MARK: Header
    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text("App Blocking")
                    .font(.system(size: 26, weight: .black, design: .rounded))
                    .foregroundColor(VoltisTheme.primaryText(colorScheme))
                Text("Block distracting apps during focus")
                    .font(.system(size: 13))
                    .foregroundColor(VoltisTheme.secondaryText(colorScheme))
            }
            Spacer()
            Image(systemName: "shield.lefthalf.filled")
                .font(.system(size: 22, weight: .semibold))
                .foregroundColor(VoltisTheme.accentGreen)
        }
        .opacity(appeared ? 1 : 0)
    }

    // MARK: Auth Request Card
    private var authRequestCard: some View {
        VStack(spacing: 24) {
            ZStack {
                Circle()
                    .fill(VoltisTheme.accentGreen.opacity(0.12))
                    .frame(width: 100, height: 100)
                Image(systemName: "lock.shield.fill")
                    .font(.system(size: 42))
                    .foregroundColor(VoltisTheme.accentGreen)
            }

            VStack(spacing: 8) {
                Text("Screen Time Access Required")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(VoltisTheme.primaryText(colorScheme))
                    .multilineTextAlignment(.center)

                Text("Voltis uses Screen Time to block distracting apps during your focus sessions. Your actual installed apps will appear in the picker — no dummy data.")
                    .font(.system(size: 14))
                    .foregroundColor(VoltisTheme.secondaryText(colorScheme))
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
            }

            VoltisButton(title: "Allow Screen Time Access") {
                Task {
                    await focusManager.requestAuthorization()
                }
            }
        }
        .padding(28)
        .voltisCard(padding: 28)
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 20)
    }

    // MARK: Auth Denied Card
    private var authDeniedCard: some View {
        VStack(spacing: 20) {
            Image(systemName: "xmark.shield.fill")
                .font(.system(size: 48))
                .foregroundColor(.red)

            Text("Screen Time Access Denied")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(VoltisTheme.primaryText(colorScheme))
                .multilineTextAlignment(.center)

            Text("Go to Settings → Screen Time → [Your Name] → Voltis to allow access.")
                .font(.system(size: 14))
                .foregroundColor(VoltisTheme.secondaryText(colorScheme))
                .multilineTextAlignment(.center)
                .lineSpacing(4)

            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            .font(.system(size: 15, weight: .semibold))
            .foregroundColor(VoltisTheme.accentGreen)
        }
        .padding(28)
        .voltisCard(padding: 28)
        .opacity(appeared ? 1 : 0)
    }

    // MARK: Authorized Content
    @ViewBuilder
    private var authorizedContent: some View {
        VStack(spacing: 20) {

            // Status card
            blockedStatusCard

            // Pick apps button
            pickAppsButton

            // Selected apps summary
            if focusManager.hasBlockedApps {
                selectedAppsSummary
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }

            // Focus schedule
            scheduleCard
        }
        .opacity(appeared ? 1 : 0)
        .animation(.spring(response: 0.4), value: focusManager.hasBlockedApps)
    }

    // MARK: Status Card
    private var blockedStatusCard: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(
                        focusManager.hasBlockedApps
                        ? VoltisTheme.accentGreen.opacity(0.15)
                        : VoltisTheme.surfaceElevated(colorScheme)
                    )
                    .frame(width: 52, height: 52)
                Image(systemName: focusManager.hasBlockedApps ? "shield.fill" : "shield.slash.fill")
                    .font(.system(size: 22))
                    .foregroundColor(
                        focusManager.hasBlockedApps
                        ? VoltisTheme.accentGreen
                        : VoltisTheme.secondaryText(colorScheme)
                    )
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(focusManager.hasBlockedApps
                     ? "\(focusManager.blockedAppCount) App\(focusManager.blockedAppCount == 1 ? "" : "s") Selected"
                     : "No Apps Selected")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(VoltisTheme.primaryText(colorScheme))

                Text(focusManager.hasBlockedApps
                     ? "Will be blocked during focus sessions"
                     : "Tap below to pick apps to block")
                    .font(.system(size: 12))
                    .foregroundColor(VoltisTheme.secondaryText(colorScheme))
            }

            Spacer()

            // Active session indicator
            if focusManager.isSessionActive {
                VStack(spacing: 4) {
                    Circle()
                        .fill(VoltisTheme.accentGreen)
                        .frame(width: 8, height: 8)
                    Text("LIVE")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundColor(VoltisTheme.accentGreen)
                }
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: VoltisTheme.radiusLG)
                .fill(VoltisTheme.surface(colorScheme))
                .overlay(
                    RoundedRectangle(cornerRadius: VoltisTheme.radiusLG)
                        .stroke(
                            focusManager.hasBlockedApps
                            ? VoltisTheme.accentGreen.opacity(0.25)
                            : VoltisTheme.cardBorder(colorScheme),
                            lineWidth: 1
                        )
                )
        )
    }

    // MARK: Pick Apps Button
    private var pickAppsButton: some View {
        Button {
            showPicker = true
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "square.grid.2x2.fill")
                    .font(.system(size: 16, weight: .semibold))
                Text(focusManager.hasBlockedApps ? "Edit Selected Apps" : "Choose Apps to Block")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .opacity(0.5)
            }
            .foregroundColor(colorScheme == .dark ? VoltisTheme.deepGreen : .white)
            .padding(.horizontal, 20)
            .frame(height: 56)
            .background(
                RoundedRectangle(cornerRadius: VoltisTheme.radiusMD)
                    .fill(VoltisTheme.accentGreen)
                    .shadow(color: VoltisTheme.accentGreen.opacity(0.35), radius: 12, x: 0, y: 4)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: Selected Apps Summary
    private var selectedAppsSummary: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("BLOCKED DURING SESSIONS")
                .font(.system(size: 11, weight: .semibold))
                .tracking(1.5)
                .foregroundColor(VoltisTheme.secondaryText(colorScheme))

            // Show chips for each type selected
            VStack(spacing: 10) {
                if !focusManager.selection.applicationTokens.isEmpty {
                    SelectionRow(
                        icon: "app.fill",
                        color: VoltisTheme.accentGreen,
                        label: "\(focusManager.selection.applicationTokens.count) App\(focusManager.selection.applicationTokens.count == 1 ? "" : "s")"
                    )
                }
                if !focusManager.selection.categoryTokens.isEmpty {
                    SelectionRow(
                        icon: "square.grid.2x2.fill",
                        color: Color.orange,
                        label: "\(focusManager.selection.categoryTokens.count) App Categor\(focusManager.selection.categoryTokens.count == 1 ? "y" : "ies")"
                    )
                }
                if !focusManager.selection.webDomainTokens.isEmpty {
                    SelectionRow(
                        icon: "globe",
                        color: Color.blue,
                        label: "\(focusManager.selection.webDomainTokens.count) Website\(focusManager.selection.webDomainTokens.count == 1 ? "" : "s")"
                    )
                }
            }

            // Clear button
            Button {
                focusManager.saveSelection(FamilyActivitySelection())
                if !focusManager.isSessionActive {
                    focusManager.removeBlocking()
                }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "trash")
                        .font(.system(size: 12))
                    Text("Clear all blocked apps")
                        .font(.system(size: 13, weight: .medium))
                }
                .foregroundColor(.red.opacity(0.8))
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: VoltisTheme.radiusLG)
                .fill(VoltisTheme.surface(colorScheme))
                .overlay(
                    RoundedRectangle(cornerRadius: VoltisTheme.radiusLG)
                        .stroke(VoltisTheme.cardBorder(colorScheme), lineWidth: 1)
                )
        )
    }

    // MARK: Schedule Card
    private var scheduleCard: some View {
        VStack(spacing: 0) {
            HStack {
                HStack(spacing: 10) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.blue.opacity(0.12))
                            .frame(width: 32, height: 32)
                        Image(systemName: "clock.fill")
                            .font(.system(size: 14))
                            .foregroundColor(.blue)
                    }
                    VStack(alignment: .leading, spacing: 1) {
                        Text("Auto-block Schedule")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(VoltisTheme.primaryText(colorScheme))
                        Text("Block apps on a daily schedule")
                            .font(.system(size: 12))
                            .foregroundColor(VoltisTheme.secondaryText(colorScheme))
                    }
                }
                Spacer()
                Toggle("", isOn: $scheduleEnabled)
                    .tint(VoltisTheme.accentGreen)
            }
            .padding(18)

            if scheduleEnabled {
                Divider().padding(.leading, 18).opacity(0.4)

                HStack(spacing: 0) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Start")
                            .font(.system(size: 11, weight: .semibold))
                            .tracking(1)
                            .foregroundColor(VoltisTheme.secondaryText(colorScheme))
                        DatePicker("", selection: $startTime, displayedComponents: .hourAndMinute)
                            .labelsHidden()
                    }
                    Spacer()
                    VStack(alignment: .leading, spacing: 6) {
                        Text("End")
                            .font(.system(size: 11, weight: .semibold))
                            .tracking(1)
                            .foregroundColor(VoltisTheme.secondaryText(colorScheme))
                        DatePicker("", selection: $endTime, displayedComponents: .hourAndMinute)
                            .labelsHidden()
                    }
                }
                .padding(18)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .background(
            RoundedRectangle(cornerRadius: VoltisTheme.radiusLG)
                .fill(VoltisTheme.surface(colorScheme))
                .overlay(
                    RoundedRectangle(cornerRadius: VoltisTheme.radiusLG)
                        .stroke(VoltisTheme.cardBorder(colorScheme), lineWidth: 1)
                )
        )
        .animation(.spring(response: 0.35), value: scheduleEnabled)
    }
}

// MARK: - Selection Summary Row
private struct SelectionRow: View {
    let icon: String
    let color: Color
    let label: String

    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(color.opacity(0.12))
                    .frame(width: 32, height: 32)
                Image(systemName: icon)
                    .font(.system(size: 14))
                    .foregroundColor(color)
            }
            Text(label)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(VoltisTheme.primaryText(colorScheme))
            Spacer()
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(color)
        }
    }
}

// MARK: - FamilyActivityPicker Sheet
// Wraps the system picker in a Voltis-styled sheet.
struct FamilyActivityPickerSheet: View {
    let selection: FamilyActivitySelection
    let onSave: (FamilyActivitySelection) -> Void

    @State private var currentSelection: FamilyActivitySelection
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme

    init(selection: FamilyActivitySelection, onSave: @escaping (FamilyActivitySelection) -> Void) {
        self.selection = selection
        self.onSave = onSave
        _currentSelection = State(initialValue: selection)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Context banner
                HStack(spacing: 12) {
                    Image(systemName: "info.circle.fill")
                        .foregroundColor(VoltisTheme.accentGreen)
                    Text("Select the apps, categories, or websites you want to block during focus sessions.")
                        .font(.system(size: 13))
                        .foregroundColor(VoltisTheme.secondaryText(colorScheme))
                }
                .padding(14)
                .background(VoltisTheme.accentGreen.opacity(0.08))

                // The actual system picker — shows real installed apps
                FamilyActivityPicker(selection: $currentSelection)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .navigationTitle("Choose Apps to Block")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(currentSelection)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .foregroundColor(VoltisTheme.accentGreen)
                }
            }
        }
    }
}

#Preview {
    BlockedAppsPage()
        .environmentObject(FocusManager.shared)
}
