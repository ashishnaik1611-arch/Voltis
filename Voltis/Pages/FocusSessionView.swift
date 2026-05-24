import SwiftUI
import Combine

// MARK: - Focus Session View
// • Real countdown timer (background-safe via Date math in FocusManager)
// • Activates ManagedSettings blocking on start, removes it on end/complete
// • Hardcore mode: no early exit allowed
// • Survives app restarts mid-session

struct FocusSessionView: View {

    @EnvironmentObject var focusManager: FocusManager
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme

    // Pre-session config
    @State private var selectedDuration = 25
    @State private var hardcoreMode = false

    // UI state
    @State private var showEndConfirmation = false
    @State private var pulseAnimation = false
    @State private var quoteIndex = 0
    @State private var appeared = false
    @State private var showCompletionOverlay = false

    private let durations = [15, 25, 45, 60, 90]

    private let quotes = [
        "The mind is everything. What you think, you become.",
        "Deep work is the superpower of the 21st century.",
        "Focus is the art of knowing what to ignore.",
        "Small disciplines repeated with consistency lead to great achievements.",
        "Your future is created by what you do today.",
        "You don't rise to the level of your goals, you fall to the level of your systems.",
    ]

    var body: some View {
        ZStack {
            VoltisTheme.deepGreen.ignoresSafeArea()
            backgroundRings

            VStack(spacing: 0) {
                topBar
                Spacer()
                timerSection
                Spacer().frame(height: 20)
                quoteSection
                Spacer()
                if !focusManager.isSessionActive {
                    durationPicker
                    Spacer().frame(height: 24)
                }
                controlsSection
                    .padding(.bottom, 48)
            }
            .padding(.horizontal, 24)

            // Completion overlay
            if showCompletionOverlay {
                completionOverlay
                    .transition(.opacity)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.6)) { appeared = true }
            startQuoteCycle()
            startPulse()

            // If a session was restored from background, sync UI
            if focusManager.isSessionActive {
                selectedDuration = focusManager.totalSeconds / 60
                hardcoreMode = focusManager.isHardcoreMode
            }
        }
        .onChange(of: focusManager.isSessionComplete) { _, complete in
            if complete {
                withAnimation(.spring(response: 0.5)) {
                    showCompletionOverlay = true
                }
            }
        }
        .confirmationDialog(
            hardcoreMode ? "Hardcore Mode Active" : "End Session?",
            isPresented: $showEndConfirmation,
            titleVisibility: .visible
        ) {
            if hardcoreMode {
                Button("I Give Up (End Anyway)", role: .destructive) {
                    focusManager.endSession()
                    dismiss()
                }
            } else {
                Button("End Session", role: .destructive) {
                    focusManager.endSession()
                    dismiss()
                }
            }
            Button("Keep Going", role: .cancel) { }
        } message: {
            Text(hardcoreMode
                 ? "Hardcore mode is active. Ending early counts as a failure and breaks your streak."
                 : "Your session will end and blocked apps will be unblocked.")
        }
    }

    // MARK: Background Rings
    private var backgroundRings: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.04), lineWidth: 1)
                .frame(width: 480, height: 480)
                .scaleEffect(pulseAnimation ? 1.06 : 1.0)
            Circle()
                .stroke(Color.white.opacity(0.025), lineWidth: 1)
                .frame(width: 620, height: 620)
                .scaleEffect(pulseAnimation ? 1.035 : 1.0)
        }
        .animation(.easeInOut(duration: 4).repeatForever(autoreverses: true), value: pulseAnimation)
    }

    // MARK: Top Bar
    private var topBar: some View {
        HStack {
            Button {
                if focusManager.isSessionActive {
                    showEndConfirmation = true
                } else {
                    dismiss()
                }
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(VoltisTheme.cream.opacity(0.7))
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(Color.white.opacity(0.1)))
            }

            Spacer()

            // Status indicator
            if focusManager.isSessionActive {
                HStack(spacing: 6) {
                    Circle()
                        .fill(focusManager.isHardcoreMode ? Color.orange : VoltisTheme.accentGreen)
                        .frame(width: 7, height: 7)
                        .scaleEffect(pulseAnimation ? 1.3 : 1.0)
                    Text(focusManager.isHardcoreMode ? "HARDCORE" : "FOCUSING")
                        .font(.system(size: 11, weight: .bold))
                        .tracking(2)
                        .foregroundColor(VoltisTheme.cream.opacity(0.8))
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Capsule().fill(Color.white.opacity(0.1)))
                .animation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true), value: pulseAnimation)
            } else {
                // Hardcore toggle (only when not in session)
                Button {
                    withAnimation(.spring(response: 0.35)) {
                        hardcoreMode.toggle()
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "flame.fill")
                            .font(.system(size: 12, weight: .bold))
                        Text("Hardcore")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundColor(hardcoreMode ? VoltisTheme.deepGreen : VoltisTheme.cream.opacity(0.7))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(hardcoreMode ? Color.orange : Color.white.opacity(0.1)))
                }
            }
        }
        .padding(.top, 8)
    }

    // MARK: Timer Ring
    private var timerSection: some View {
        ZStack {
            // Track
            Circle()
                .stroke(Color.white.opacity(0.1), lineWidth: 10)
                .frame(width: 250, height: 250)

            // Progress
            Circle()
                .trim(from: 0, to: focusManager.isSessionActive ? focusManager.progress : 1.0)
                .stroke(
                    focusManager.isHardcoreMode ? Color.orange : VoltisTheme.accentGreen,
                    style: StrokeStyle(lineWidth: 10, lineCap: .round)
                )
                .frame(width: 250, height: 250)
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 1), value: focusManager.progress)

            // Glow dot at tip
            if focusManager.isSessionActive {
                Circle()
                    .fill(focusManager.isHardcoreMode ? Color.orange : VoltisTheme.accentGreen)
                    .frame(width: 12, height: 12)
                    .offset(y: -125)
                    .rotationEffect(.degrees(-90 + Double(1 - focusManager.progress) * 360))
                    .shadow(color: focusManager.isHardcoreMode ? Color.orange : VoltisTheme.accentGreen, radius: 6)
                    .animation(.linear(duration: 1), value: focusManager.progress)
            }

            // Center content
            VStack(spacing: 8) {
                if focusManager.isSessionActive {
                    Text(focusManager.isHardcoreMode ? "HARDCORE" : "DEEP WORK")
                        .font(.system(size: 10, weight: .bold))
                        .tracking(3)
                        .foregroundColor(VoltisTheme.cream.opacity(0.45))
                }

                Text(focusManager.isSessionActive ? focusManager.timeString : String(format: "%02d:00", selectedDuration))
                    .font(.system(size: 56, weight: .black, design: .monospaced))
                    .foregroundColor(VoltisTheme.cream)
                    .contentTransition(.numericText(countsDown: true))
                    .animation(.linear(duration: 1), value: focusManager.secondsRemaining)

                if !focusManager.isSessionActive {
                    Text("tap play to start")
                        .font(.system(size: 11, weight: .medium))
                        .tracking(1)
                        .foregroundColor(VoltisTheme.cream.opacity(0.3))
                }

                // Blocked apps indicator
                if focusManager.hasBlockedApps && !focusManager.isSessionActive {
                    HStack(spacing: 5) {
                        Image(systemName: "shield.fill")
                            .font(.system(size: 10))
                            .foregroundColor(VoltisTheme.accentGreen)
                        Text("\(focusManager.blockedAppCount) apps will be blocked")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(VoltisTheme.accentGreen)
                    }
                    .padding(.top, 4)
                }
            }
        }
        .scaleEffect(appeared ? 1 : 0.85)
        .opacity(appeared ? 1 : 0)
    }

    // MARK: Quote
    private var quoteSection: some View {
        Text("\u{201C}\(quotes[quoteIndex])\u{201D}")
            .font(.system(size: 13, weight: .medium, design: .serif))
            .foregroundColor(VoltisTheme.cream.opacity(0.5))
            .multilineTextAlignment(.center)
            .padding(.horizontal, 32)
            .frame(minHeight: 48)
            .id(quoteIndex)
            .transition(.opacity)
    }

    // MARK: Duration Picker (pre-session only)
    private var durationPicker: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("DURATION")
                .font(.system(size: 10, weight: .bold))
                .tracking(2.5)
                .foregroundColor(VoltisTheme.cream.opacity(0.35))

            HStack(spacing: 8) {
                ForEach(durations, id: \.self) { d in
                    Button {
                        selectedDuration = d
                    } label: {
                        Text("\(d)m")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(
                                selectedDuration == d
                                ? VoltisTheme.deepGreen
                                : VoltisTheme.cream.opacity(0.55)
                            )
                            .frame(maxWidth: .infinity)
                            .frame(height: 38)
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(
                                        selectedDuration == d
                                        ? VoltisTheme.cream
                                        : Color.white.opacity(0.07)
                                    )
                            )
                    }
                    .buttonStyle(.plain)
                    .animation(.spring(response: 0.25), value: selectedDuration)
                }
            }
        }
    }

    // MARK: Controls
    private var controlsSection: some View {
        HStack(spacing: 24) {
            // Reset / stop (disabled in hardcore active)
            Button {
                if focusManager.isSessionActive {
                    showEndConfirmation = true
                }
                // If not active, reset is a no-op (already at full)
            } label: {
                Image(systemName: focusManager.isSessionActive ? "stop.fill" : "arrow.counterclockwise")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(
                        (focusManager.isSessionActive && focusManager.isHardcoreMode)
                        ? VoltisTheme.cream.opacity(0.2)
                        : VoltisTheme.cream.opacity(0.6)
                    )
                    .frame(width: 58, height: 58)
                    .background(Circle().fill(Color.white.opacity(0.08)))
            }
            .disabled(focusManager.isSessionActive && focusManager.isHardcoreMode)

            // Play / Pause
            Button {
                if focusManager.isSessionActive {
                    // In a real app you'd pause here; for now end session
                    showEndConfirmation = true
                } else {
                    startSession()
                }
            } label: {
                Image(systemName: focusManager.isSessionActive ? "pause.fill" : "play.fill")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(VoltisTheme.deepGreen)
                    .frame(width: 84, height: 84)
                    .background(
                        Circle()
                            .fill(focusManager.isHardcoreMode && focusManager.isSessionActive ? Color.orange : VoltisTheme.cream)
                            .shadow(
                                color: (focusManager.isHardcoreMode && focusManager.isSessionActive
                                        ? Color.orange : VoltisTheme.cream).opacity(0.3),
                                radius: 20, x: 0, y: 8
                            )
                    )
            }

            // Blocked apps count badge
            Button { } label: {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: "shield.fill")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(
                            focusManager.hasBlockedApps
                            ? VoltisTheme.accentGreen
                            : VoltisTheme.cream.opacity(0.3)
                        )
                        .frame(width: 58, height: 58)
                        .background(Circle().fill(Color.white.opacity(0.08)))

                    if focusManager.hasBlockedApps {
                        Text("\(focusManager.blockedAppCount)")
                            .font(.system(size: 9, weight: .black))
                            .foregroundColor(.white)
                            .frame(width: 16, height: 16)
                            .background(Circle().fill(VoltisTheme.accentGreen))
                            .offset(x: 2, y: -2)
                    }
                }
            }
            .disabled(true) // informational only
        }
    }

    // MARK: Completion Overlay
    private var completionOverlay: some View {
        ZStack {
            VoltisTheme.deepGreen.opacity(0.95).ignoresSafeArea()

            VStack(spacing: 28) {
                // Trophy
                ZStack {
                    Circle()
                        .fill(Color.yellow.opacity(0.15))
                        .frame(width: 120, height: 120)
                    Text("🏆")
                        .font(.system(size: 60))
                }

                VStack(spacing: 8) {
                    Text("Session Complete!")
                        .font(.system(size: 30, weight: .black, design: .rounded))
                        .foregroundColor(VoltisTheme.cream)
                    Text("You stayed focused for \(focusManager.totalSeconds / 60) minutes.")
                        .font(.system(size: 15))
                        .foregroundColor(VoltisTheme.cream.opacity(0.65))
                }

                // XP earned
                HStack(spacing: 10) {
                    Image(systemName: "bolt.fill")
                        .foregroundColor(VoltisTheme.accentGreen)
                    Text("+\(focusManager.totalSeconds / 60) XP earned")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(VoltisTheme.cream)
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 14)
                .background(
                    Capsule().fill(Color.white.opacity(0.1))
                )

                Button {
                    withAnimation { showCompletionOverlay = false }
                    dismiss()
                } label: {
                    Text("Back to Dashboard")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundColor(VoltisTheme.deepGreen)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(VoltisTheme.cream)
                        .cornerRadius(VoltisTheme.radiusMD)
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 32)
            }
        }
    }

    // MARK: Helpers
    private func startSession() {
        withAnimation(.spring(response: 0.4)) {
            focusManager.startSession(durationMinutes: selectedDuration, hardcoreMode: hardcoreMode)
        }
    }

    private func startPulse() {
        withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
            pulseAnimation = true
        }
    }

    private func startQuoteCycle() {
        Timer.scheduledTimer(withTimeInterval: 8, repeats: true) { _ in
            withAnimation(.easeInOut(duration: 0.5)) {
                quoteIndex = (quoteIndex + 1) % quotes.count
            }
        }
    }
}

#Preview {
    FocusSessionView()
        .environmentObject(FocusManager.shared)
}
