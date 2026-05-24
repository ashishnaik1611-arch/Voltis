import SwiftUI

// MARK: - Achievement Model
struct Achievement: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let icon: String
    let iconColor: Color
    let xpReward: Int
    var isUnlocked: Bool
    var progress: CGFloat // 0-1
}

// MARK: - Gamification Page
struct GamificationPage: View {

    @Environment(\.colorScheme) var colorScheme
    @State private var appeared = false
    @State private var xpAnimated = false
    @State private var selectedTab = 0

    private let xp = 2340
    private let level = 8
    private let xpToNext = 660
    private let nextLevelXP = 3000

    private let achievements: [Achievement] = [
        Achievement(title: "First Focus",      description: "Complete your first session",           icon: "bolt.fill",           iconColor: VoltisTheme.accentGreen, xpReward: 50,  isUnlocked: true,  progress: 1.0),
        Achievement(title: "Streak Starter",   description: "Maintain a 3-day streak",              icon: "flame.fill",           iconColor: .orange,                  xpReward: 100, isUnlocked: true,  progress: 1.0),
        Achievement(title: "Week Warrior",     description: "7-day focus streak",                   icon: "calendar.badge.clock", iconColor: .yellow,                  xpReward: 250, isUnlocked: true,  progress: 1.0),
        Achievement(title: "Deep Diver",       description: "Complete a 90-min session",            icon: "brain.head.profile",   iconColor: VoltisTheme.softGreen,    xpReward: 150, isUnlocked: false, progress: 0.6),
        Achievement(title: "Century Club",     description: "100 total focus hours",               icon: "trophy.fill",          iconColor: .yellow,                  xpReward: 500, isUnlocked: false, progress: 0.43),
        Achievement(title: "App Destroyer",    description: "Block 10+ apps simultaneously",       icon: "shield.lefthalf.filled",iconColor: .red,                    xpReward: 200, isUnlocked: false, progress: 0.7),
        Achievement(title: "Hardcore Hero",    description: "Complete 10 hardcore sessions",       icon: "bolt.badge.clock",     iconColor: .orange,                  xpReward: 300, isUnlocked: false, progress: 0.2),
        Achievement(title: "Consistency King", description: "30-day focus streak",                  icon: "crown.fill",           iconColor: Color(hex: "#FFD700"),    xpReward: 1000,isUnlocked: false, progress: 0.23),
    ]

    private let milestones: [(label: String, xp: Int, reached: Bool)] = [
        ("Beginner",     0,    true),
        ("Focused",      500,  true),
        ("Disciplined",  1500, true),
        ("Deep Worker",  3000, false),
        ("Flow Master",  6000, false),
    ]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                Spacer().frame(height: 16)

                // Header
                headerSection

                Spacer().frame(height: 24)

                // Level card
                levelCard

                Spacer().frame(height: 24)

                // Tab: Achievements / Milestones
                tabSelector

                Spacer().frame(height: 20)

                if selectedTab == 0 {
                    achievementsGrid
                } else {
                    milestonesSection
                }

                Spacer().frame(height: 100)
            }
            .padding(.horizontal, 20)
        }
        .background(VoltisTheme.background(colorScheme).ignoresSafeArea())
        .onAppear {
            withAnimation(.spring(response: 0.5).delay(0.05)) {
                appeared = true
            }
            withAnimation(.spring(response: 0.8).delay(0.3)) {
                xpAnimated = true
            }
        }
    }

    // MARK: Header
    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text("Achievements")
                    .font(.system(size: 26, weight: .black, design: .rounded))
                    .foregroundColor(VoltisTheme.primaryText(colorScheme))
                Text("Level up your focus game")
                    .font(.system(size: 13))
                    .foregroundColor(VoltisTheme.secondaryText(colorScheme))
            }
            Spacer()
            Image(systemName: "crown.fill")
                .font(.system(size: 22, weight: .semibold))
                .foregroundColor(Color(hex: "#FFD700"))
        }
        .opacity(appeared ? 1 : 0)
    }

    // MARK: Level Card
    private var levelCard: some View {
        ZStack {
            RoundedRectangle(cornerRadius: VoltisTheme.radiusXL)
                .fill(
                    LinearGradient(
                        colors: [VoltisTheme.deepGreen, Color(hex: "#006A64")],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    )
                )

            // Decorative
            Circle()
                .fill(Color.white.opacity(0.04))
                .frame(width: 200, height: 200)
                .offset(x: 80, y: -40)

            HStack(spacing: 20) {
                // Level badge
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.12))
                        .frame(width: 80, height: 80)

                    VStack(spacing: 0) {
                        Text("LVL")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(VoltisTheme.cream.opacity(0.6))
                        Text("\(level)")
                            .font(.system(size: 32, weight: .black, design: .rounded))
                            .foregroundColor(VoltisTheme.cream)
                    }
                }

                // XP info
                VStack(alignment: .leading, spacing: 8) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Deep Worker")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(VoltisTheme.accentGreen)
                        Text("\(xp) XP")
                            .font(.system(size: 26, weight: .black, design: .rounded))
                            .foregroundColor(VoltisTheme.cream)
                    }

                    // XP progress bar
                    VStack(alignment: .leading, spacing: 4) {
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.white.opacity(0.15))
                                .frame(height: 8)

                            RoundedRectangle(cornerRadius: 4)
                                .fill(VoltisTheme.accentGreen)
                                .frame(
                                    width: xpAnimated
                                        ? UIScreen.main.bounds.width * 0.32
                                        : 0,
                                    height: 8
                                )
                                .animation(.spring(response: 0.8).delay(0.3), value: xpAnimated)
                        }

                        Text("\(xpToNext) XP to Level \(level + 1)")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(VoltisTheme.cream.opacity(0.55))
                    }
                }

                Spacer()
            }
            .padding(24)
        }
        .opacity(appeared ? 1 : 0)
    }

    // MARK: Tab Selector
    private var tabSelector: some View {
        HStack(spacing: 0) {
            ForEach(["Achievements", "Milestones"], id: \.self) { tab in
                let i = tab == "Achievements" ? 0 : 1
                Button {
                    withAnimation(.spring(response: 0.3)) { selectedTab = i }
                } label: {
                    Text(tab)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(
                            selectedTab == i
                            ? (colorScheme == .dark ? VoltisTheme.deepGreen : .white)
                            : VoltisTheme.secondaryText(colorScheme)
                        )
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            Group {
                                if selectedTab == i {
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(VoltisTheme.accentGreen)
                                }
                            }
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(VoltisTheme.surface(colorScheme))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(VoltisTheme.cardBorder(colorScheme), lineWidth: 1)
                )
        )
    }

    // MARK: Achievements Grid
    private var achievementsGrid: some View {
        LazyVGrid(
            columns: [GridItem(.flexible()), GridItem(.flexible())],
            spacing: 14
        ) {
            ForEach(Array(achievements.enumerated()), id: \.element.id) { index, ach in
                AchievementCard(achievement: ach)
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 20)
                    .animation(
                        .spring(response: 0.5).delay(Double(index) * 0.06),
                        value: appeared
                    )
            }
        }
    }

    // MARK: Milestones
    private var milestonesSection: some View {
        VStack(spacing: 0) {
            ForEach(Array(milestones.enumerated()), id: \.offset) { i, milestone in
                HStack(spacing: 16) {
                    // Circle indicator
                    ZStack {
                        Circle()
                            .stroke(
                                milestone.reached
                                ? VoltisTheme.accentGreen
                                : VoltisTheme.cardBorder(colorScheme),
                                lineWidth: 2
                            )
                            .frame(width: 40, height: 40)

                        if milestone.reached {
                            Image(systemName: "checkmark")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(VoltisTheme.accentGreen)
                        } else {
                            Circle()
                                .fill(VoltisTheme.cardBorder(colorScheme))
                                .frame(width: 10, height: 10)
                        }
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text(milestone.label)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(
                                milestone.reached
                                ? VoltisTheme.primaryText(colorScheme)
                                : VoltisTheme.secondaryText(colorScheme)
                            )
                        Text("\(milestone.xp) XP")
                            .font(.system(size: 12))
                            .foregroundColor(VoltisTheme.secondaryText(colorScheme))
                    }

                    Spacer()

                    if milestone.reached {
                        Image(systemName: "crown.fill")
                            .font(.system(size: 16))
                            .foregroundColor(Color(hex: "#FFD700"))
                    }
                }
                .padding(.vertical, 16)

                if i < milestones.count - 1 {
                    // Connector line
                    HStack {
                        Rectangle()
                            .fill(
                                milestones[i].reached && milestones[i+1].reached
                                ? VoltisTheme.accentGreen.opacity(0.5)
                                : VoltisTheme.cardBorder(colorScheme)
                            )
                            .frame(width: 2, height: 24)
                            .padding(.leading, 19)
                        Spacer()
                    }
                }
            }
        }
        .padding(20)
        .voltisCard(padding: 20)
        .opacity(appeared ? 1 : 0)
    }
}

// MARK: - Achievement Card
struct AchievementCard: View {
    let achievement: Achievement
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(
                            achievement.isUnlocked
                            ? achievement.iconColor.opacity(0.15)
                            : VoltisTheme.surfaceElevated(colorScheme)
                        )
                        .frame(width: 40, height: 40)

                    Image(systemName: achievement.icon)
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(
                            achievement.isUnlocked
                            ? achievement.iconColor
                            : VoltisTheme.secondaryText(colorScheme).opacity(0.4)
                        )
                }
                .grayscale(achievement.isUnlocked ? 0 : 1)

                Spacer()

                // XP chip
                Text("+\(achievement.xpReward)")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(
                        achievement.isUnlocked
                        ? VoltisTheme.accentGreen
                        : VoltisTheme.secondaryText(colorScheme).opacity(0.4)
                    )
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(
                                achievement.isUnlocked
                                ? VoltisTheme.accentGreen.opacity(0.1)
                                : VoltisTheme.surfaceElevated(colorScheme)
                            )
                    )
            }

            Text(achievement.title)
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(
                    achievement.isUnlocked
                    ? VoltisTheme.primaryText(colorScheme)
                    : VoltisTheme.secondaryText(colorScheme).opacity(0.5)
                )
                .lineLimit(1)

            Text(achievement.description)
                .font(.system(size: 10))
                .foregroundColor(VoltisTheme.secondaryText(colorScheme).opacity(0.6))
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)

            // Progress bar
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 3)
                    .fill(VoltisTheme.surfaceElevated(colorScheme))
                    .frame(height: 4)
                RoundedRectangle(cornerRadius: 3)
                    .fill(achievement.isUnlocked ? achievement.iconColor : VoltisTheme.accentGreen.opacity(0.4))
                    .frame(
                        width: achievement.progress * (UIScreen.main.bounds.width / 2 - 60),
                        height: 4
                    )
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: VoltisTheme.radiusLG)
                .fill(VoltisTheme.surface(colorScheme))
                .overlay(
                    RoundedRectangle(cornerRadius: VoltisTheme.radiusLG)
                        .stroke(
                            achievement.isUnlocked
                            ? achievement.iconColor.opacity(0.2)
                            : VoltisTheme.cardBorder(colorScheme),
                            lineWidth: 1
                        )
                )
                .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 2)
        )
        .opacity(achievement.isUnlocked ? 1 : 0.75)
    }
}

#Preview {
    GamificationPage()
}
