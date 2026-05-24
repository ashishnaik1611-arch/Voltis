import SwiftUI

struct HomePage: View {

    @EnvironmentObject var focusManager: FocusManager
    @Environment(\.colorScheme) var colorScheme
    @State private var appeared = false
    @State private var pulseRing = false
    @State private var showFocusSession = false

    // Sample state
    private let streak = 7
    private let focusScore = 82
    private let todayMinutes = 124
    private let xp = 2340
    private let level = 8
    private let userName = "Ashish"

    private let recentSessions: [RecentSession] = [
        RecentSession(title: "Deep Work Block", duration: "52 min", time: "9:00 AM", xp: 52),
        RecentSession(title: "Writing Sprint",  duration: "28 min", time: "11:30 AM", xp: 28),
        RecentSession(title: "Code Flow",       duration: "44 min", time: "2:00 PM", xp: 44),
    ]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                // Top safe area spacer
                Spacer().frame(height: 16)

                // MARK: Header
                headerSection

                Spacer().frame(height: 24)

                // MARK: Streak + Score Row
                streakScoreRow

                Spacer().frame(height: 24)

                // MARK: Focus Card (hero)
                focusHeroCard

                Spacer().frame(height: 24)

                // MARK: Quick Stats Row
                quickStatsRow

                Spacer().frame(height: 24)

                // MARK: Recent Sessions
                recentSessionsSection

                Spacer().frame(height: 100) // bottom nav clearance
            }
            .padding(.horizontal, 20)
        }
        .background(VoltisTheme.background(colorScheme).ignoresSafeArea())
        .fullScreenCover(isPresented: $showFocusSession) {
            FocusSessionView()
                .environmentObject(focusManager)
        }
        .onAppear {
            withAnimation(.spring(response: 0.6).delay(0.05)) {
                appeared = true
            }
        }
    }

    // MARK: Header
    private var headerSection: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text(greetingText)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(VoltisTheme.secondaryText(colorScheme))

                Text(userName)
                    .font(.system(size: 28, weight: .black, design: .rounded))
                    .foregroundColor(VoltisTheme.primaryText(colorScheme))
            }

            Spacer()

            // XP Badge
            HStack(spacing: 6) {
                Image(systemName: "bolt.fill")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(VoltisTheme.accentGreen)
                Text("\(xp) XP")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundColor(VoltisTheme.primaryText(colorScheme))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(VoltisTheme.surface(colorScheme))
                    .overlay(
                        Capsule().stroke(VoltisTheme.cardBorder(colorScheme), lineWidth: 1)
                    )
            )
        }
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : -12)
    }

    // MARK: Streak + Score
    private var streakScoreRow: some View {
        HStack(spacing: 14) {
            // Streak card
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    Text("🔥")
                        .font(.system(size: 18))
                    Text("Streak")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(VoltisTheme.secondaryText(colorScheme))
                }
                Text("\(streak)")
                    .font(.system(size: 32, weight: .black, design: .rounded))
                    .foregroundColor(VoltisTheme.primaryText(colorScheme))
                Text("days in a row")
                    .font(.system(size: 11))
                    .foregroundColor(VoltisTheme.secondaryText(colorScheme))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: VoltisTheme.radiusLG)
                    .fill(VoltisTheme.surface(colorScheme))
                    .overlay(
                        RoundedRectangle(cornerRadius: VoltisTheme.radiusLG)
                            .stroke(VoltisTheme.cardBorder(colorScheme), lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 3)
            )

            // Focus score card
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    Image(systemName: "brain.fill")
                        .font(.system(size: 13))
                        .foregroundColor(VoltisTheme.accentGreen)
                    Text("Focus Score")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(VoltisTheme.secondaryText(colorScheme))
                }
                Text("\(focusScore)")
                    .font(.system(size: 32, weight: .black, design: .rounded))
                    .foregroundColor(VoltisTheme.primaryText(colorScheme))
                Text("out of 100")
                    .font(.system(size: 11))
                    .foregroundColor(VoltisTheme.secondaryText(colorScheme))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: VoltisTheme.radiusLG)
                    .fill(VoltisTheme.deepGreen)
                    .shadow(color: VoltisTheme.deepGreen.opacity(0.4), radius: 12, x: 0, y: 4)
            )
        }
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 12)
    }

    // MARK: Focus Hero Card
    private var focusHeroCard: some View {
        ZStack {
            // Background
            RoundedRectangle(cornerRadius: VoltisTheme.radiusXL)
                .fill(
                    LinearGradient(
                        colors: [
                            VoltisTheme.deepGreen,
                            Color(hex: "#006A64"),
                            Color(hex: "#00857D")
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            // Decorative rings
            Circle()
                .stroke(Color.white.opacity(0.06), lineWidth: 1)
                .frame(width: 280, height: 280)
                .offset(x: 80, y: -40)

            Circle()
                .stroke(Color.white.opacity(0.04), lineWidth: 1)
                .frame(width: 200, height: 200)
                .offset(x: 100, y: 40)

            VStack(alignment: .leading, spacing: 0) {
                // Status chip
                HStack(spacing: 6) {
                    Circle()
                        .fill(Color(hex: "#52FF8A"))
                        .frame(width: 7, height: 7)
                        .scaleEffect(pulseRing ? 1.3 : 1.0)
                        .animation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true), value: pulseRing)
                    Text("Ready to focus")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(VoltisTheme.cream.opacity(0.8))
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(Capsule().fill(Color.white.opacity(0.1)))

                Spacer().frame(height: 20)

                Text("Start Your\nDeep Work Session")
                    .font(.system(size: 26, weight: .black, design: .rounded))
                    .foregroundColor(VoltisTheme.cream)
                    .lineSpacing(2)

                Spacer().frame(height: 8)

                Text("Block distractions · Earn XP · Build your streak")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(VoltisTheme.cream.opacity(0.6))

                Spacer().frame(height: 28)

                // Start Button
                Button {
                    showFocusSession = true
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "bolt.fill")
                            .font(.system(size: 14, weight: .bold))
                        Text("Start Focus Session")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                    }
                    .foregroundColor(VoltisTheme.deepGreen)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(VoltisTheme.cream)
                    .cornerRadius(VoltisTheme.radiusMD)
                }
                .buttonStyle(.plain)
            }
            .padding(24)
        }
        .frame(maxWidth: .infinity)
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 16)
        .onAppear { pulseRing = true }
    }

    // MARK: Quick Stats
    private var quickStatsRow: some View {
        HStack(spacing: 12) {
            StatMiniCard(
                title: "Today",
                value: "\(todayMinutes)m",
                subtitle: "focused",
                icon: "timer",
                accent: VoltisTheme.accentGreen
            )
            StatMiniCard(
                title: "Level \(level)",
                value: "Lv.\(level)",
                subtitle: "focus level",
                icon: "star.fill",
                accent: Color.orange
            )
            StatMiniCard(
                title: "Sessions",
                value: "3",
                subtitle: "today",
                icon: "checkmark.seal.fill",
                accent: VoltisTheme.softGreen
            )
        }
        .opacity(appeared ? 1 : 0)
    }

    // MARK: Recent Sessions
    private var recentSessionsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Recent Sessions")
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundColor(VoltisTheme.primaryText(colorScheme))
                Spacer()
                Text("See all")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(VoltisTheme.accentGreen)
            }

            VStack(spacing: 10) {
                ForEach(recentSessions) { session in
                    RecentSessionRow(session: session)
                }
            }
        }
        .opacity(appeared ? 1 : 0)
    }

    // MARK: Greeting
    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 0..<12: return "Good morning,"
        case 12..<17: return "Good afternoon,"
        default: return "Good evening,"
        }
    }
}

// MARK: - Recent Session Model
struct RecentSession: Identifiable {
    let id = UUID()
    let title: String
    let duration: String
    let time: String
    let xp: Int
}

// MARK: - Recent Session Row
struct RecentSessionRow: View {
    let session: RecentSession
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        HStack(spacing: 14) {
            // Icon
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(VoltisTheme.accentGreen.opacity(0.12))
                    .frame(width: 44, height: 44)
                Image(systemName: "bolt.fill")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(VoltisTheme.accentGreen)
            }

            // Title + time
            VStack(alignment: .leading, spacing: 3) {
                Text(session.title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(VoltisTheme.primaryText(colorScheme))
                Text(session.time)
                    .font(.system(size: 12))
                    .foregroundColor(VoltisTheme.secondaryText(colorScheme))
            }

            Spacer()

            // Duration + XP
            VStack(alignment: .trailing, spacing: 3) {
                Text(session.duration)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(VoltisTheme.primaryText(colorScheme))
                HStack(spacing: 3) {
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 9))
                        .foregroundColor(VoltisTheme.accentGreen)
                    Text("+\(session.xp) XP")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(VoltisTheme.accentGreen)
                }
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: VoltisTheme.radiusMD)
                .fill(VoltisTheme.surface(colorScheme))
                .overlay(
                    RoundedRectangle(cornerRadius: VoltisTheme.radiusMD)
                        .stroke(VoltisTheme.cardBorder(colorScheme), lineWidth: 1)
                )
        )
    }
}

#Preview {
    HomePage()
}
