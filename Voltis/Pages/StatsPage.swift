import SwiftUI

struct StatsPage: View {

    @Environment(\.colorScheme) var colorScheme
    @State private var appeared = false
    @State private var selectedPeriod = 0
    private let periods = ["Week", "Month", "Year"]

    // Sample data
    private let weeklyData: [CGFloat] = [0.4, 0.7, 0.5, 0.9, 0.6, 0.85, 0.3]
    private let weekdays = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
    private let heatmapData: [[CGFloat]] = [
        [0.0, 0.4, 0.8, 0.3, 0.0, 0.6, 0.9],
        [0.5, 0.2, 0.7, 0.9, 0.4, 0.0, 0.6],
        [0.3, 0.8, 0.5, 0.0, 0.7, 0.5, 0.4],
        [0.9, 0.6, 0.0, 0.8, 0.3, 0.9, 0.7],
    ]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                Spacer().frame(height: 16)

                // Header
                headerSection

                Spacer().frame(height: 24)

                // Period selector
                periodSelector

                Spacer().frame(height: 24)

                // Summary cards
                summaryCards

                Spacer().frame(height: 24)

                // Weekly bar chart
                weeklyChartSection

                Spacer().frame(height: 24)

                // Focus heatmap
                heatmapSection

                Spacer().frame(height: 24)

                // XP Progress
                xpProgressSection

                Spacer().frame(height: 24)

                // Insights
                insightsSection

                Spacer().frame(height: 100)
            }
            .padding(.horizontal, 20)
        }
        .background(VoltisTheme.background(colorScheme).ignoresSafeArea())
        .onAppear {
            withAnimation(.spring(response: 0.5).delay(0.05)) {
                appeared = true
            }
        }
    }

    // MARK: Header
    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text("Analytics")
                    .font(.system(size: 26, weight: .black, design: .rounded))
                    .foregroundColor(VoltisTheme.primaryText(colorScheme))
                Text("Track your focus journey")
                    .font(.system(size: 13))
                    .foregroundColor(VoltisTheme.secondaryText(colorScheme))
            }
            Spacer()
            Image(systemName: "chart.bar.xaxis")
                .font(.system(size: 22, weight: .semibold))
                .foregroundColor(VoltisTheme.accentGreen)
        }
        .opacity(appeared ? 1 : 0)
    }

    // MARK: Period Selector
    private var periodSelector: some View {
        HStack(spacing: 0) {
            ForEach(Array(periods.enumerated()), id: \.offset) { index, period in
                Button {
                    withAnimation(.spring(response: 0.3)) {
                        selectedPeriod = index
                    }
                } label: {
                    Text(period)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(
                            selectedPeriod == index
                            ? (colorScheme == .dark ? VoltisTheme.deepGreen : .white)
                            : VoltisTheme.secondaryText(colorScheme)
                        )
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            Group {
                                if selectedPeriod == index {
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

    // MARK: Summary Cards
    private var summaryCards: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                StatMiniCard(
                    title: "Total Focus",
                    value: "14.2h",
                    subtitle: "this week",
                    icon: "clock.fill",
                    accent: VoltisTheme.accentGreen
                )
                StatMiniCard(
                    title: "Sessions",
                    value: "23",
                    subtitle: "this week",
                    icon: "bolt.fill",
                    accent: Color.orange
                )
            }
            HStack(spacing: 12) {
                StatMiniCard(
                    title: "Best Day",
                    value: "3.8h",
                    subtitle: "Thursday",
                    icon: "trophy.fill",
                    accent: Color.yellow
                )
                StatMiniCard(
                    title: "Avg Session",
                    value: "37m",
                    subtitle: "per session",
                    icon: "timer",
                    accent: VoltisTheme.softGreen
                )
            }
        }
        .opacity(appeared ? 1 : 0)
    }

    // MARK: Weekly Chart
    private var weeklyChartSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Weekly Focus")
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundColor(VoltisTheme.primaryText(colorScheme))
                Spacer()
                Text("hours/day")
                    .font(.system(size: 11))
                    .foregroundColor(VoltisTheme.secondaryText(colorScheme))
            }

            // Bar Chart
            HStack(alignment: .bottom, spacing: 8) {
                ForEach(Array(weeklyData.enumerated()), id: \.offset) { i, value in
                    VStack(spacing: 6) {
                        // Bar
                        RoundedRectangle(cornerRadius: 6)
                            .fill(
                                i == weeklyData.indices.max(by: { weeklyData[$0] < weeklyData[$1] })
                                ? LinearGradient(
                                    colors: [VoltisTheme.accentGreen, VoltisTheme.softGreen],
                                    startPoint: .bottom, endPoint: .top
                                  )
                                : LinearGradient(
                                    colors: [VoltisTheme.accentGreen.opacity(0.3), VoltisTheme.accentGreen.opacity(0.5)],
                                    startPoint: .bottom, endPoint: .top
                                  )
                            )
                            .frame(
                                maxWidth: .infinity,
                                minHeight: 8,
                                maxHeight: appeared ? max(8, value * 120) : 8
                            )
                            .animation(.spring(response: 0.6).delay(Double(i) * 0.07), value: appeared)

                        // Day label
                        Text(weekdays[i])
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(VoltisTheme.secondaryText(colorScheme))
                    }
                }
            }
            .frame(height: 140)
        }
        .padding(20)
        .voltisCard(padding: 20)
        .opacity(appeared ? 1 : 0)
    }

    // MARK: Heatmap
    private var heatmapSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Focus Heatmap")
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .foregroundColor(VoltisTheme.primaryText(colorScheme))

            VStack(spacing: 4) {
                ForEach(Array(heatmapData.enumerated()), id: \.offset) { row, week in
                    HStack(spacing: 4) {
                        ForEach(Array(week.enumerated()), id: \.offset) { col, intensity in
                            RoundedRectangle(cornerRadius: 4)
                                .fill(
                                    intensity == 0
                                    ? VoltisTheme.surfaceElevated(colorScheme)
                                    : VoltisTheme.accentGreen.opacity(intensity * 0.9 + 0.1)
                                )
                                .frame(maxWidth: .infinity)
                                .frame(height: 28)
                                .opacity(appeared ? 1 : 0)
                                .animation(
                                    .easeOut(duration: 0.4)
                                    .delay(Double(row * 7 + col) * 0.02),
                                    value: appeared
                                )
                        }
                    }
                }
            }

            // Legend
            HStack(spacing: 8) {
                Text("Less")
                    .font(.system(size: 10))
                    .foregroundColor(VoltisTheme.secondaryText(colorScheme))
                HStack(spacing: 3) {
                    ForEach([0.1, 0.3, 0.5, 0.7, 0.9], id: \.self) { v in
                        RoundedRectangle(cornerRadius: 2)
                            .fill(VoltisTheme.accentGreen.opacity(v))
                            .frame(width: 12, height: 12)
                    }
                }
                Text("More")
                    .font(.system(size: 10))
                    .foregroundColor(VoltisTheme.secondaryText(colorScheme))
            }
        }
        .padding(20)
        .voltisCard(padding: 20)
        .opacity(appeared ? 1 : 0)
    }

    // MARK: XP Progress
    private var xpProgressSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("XP Progress")
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundColor(VoltisTheme.primaryText(colorScheme))
                Spacer()
                Text("Level 8")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(VoltisTheme.accentGreen)
            }

            // XP Bar
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("2,340 XP")
                        .font(.system(size: 22, weight: .black, design: .rounded))
                        .foregroundColor(VoltisTheme.primaryText(colorScheme))
                    Spacer()
                    Text("3,000 XP")
                        .font(.system(size: 12))
                        .foregroundColor(VoltisTheme.secondaryText(colorScheme))
                }

                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(VoltisTheme.surfaceElevated(colorScheme))
                        .frame(height: 10)

                    RoundedRectangle(cornerRadius: 6)
                        .fill(
                            LinearGradient(
                                colors: [VoltisTheme.accentGreen, VoltisTheme.softGreen],
                                startPoint: .leading, endPoint: .trailing
                            )
                        )
                        .frame(width: appeared ? UIScreen.main.bounds.width * 0.55 : 0, height: 10)
                        .animation(.spring(response: 0.8).delay(0.3), value: appeared)
                }

                Text("660 XP to Level 9")
                    .font(.system(size: 11))
                    .foregroundColor(VoltisTheme.secondaryText(colorScheme))
            }
        }
        .padding(20)
        .voltisCard(padding: 20)
        .opacity(appeared ? 1 : 0)
    }

    // MARK: Insights
    private var insightsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Insights")
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .foregroundColor(VoltisTheme.primaryText(colorScheme))

            ForEach(insights, id: \.title) { insight in
                HStack(spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(insight.color.opacity(0.12))
                            .frame(width: 44, height: 44)
                        Image(systemName: insight.icon)
                            .font(.system(size: 18))
                            .foregroundColor(insight.color)
                    }
                    VStack(alignment: .leading, spacing: 3) {
                        Text(insight.title)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(VoltisTheme.primaryText(colorScheme))
                        Text(insight.body)
                            .font(.system(size: 12))
                            .foregroundColor(VoltisTheme.secondaryText(colorScheme))
                    }
                    Spacer()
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
        .opacity(appeared ? 1 : 0)
    }

    private var insights: [(title: String, body: String, icon: String, color: Color)] {
        [
            ("Peak Focus Hour", "You do your best work at 9 AM", "sun.max.fill", Color.orange),
            ("Streak Builder", "7-day streak! Keep it going", "flame.fill", Color.red),
            ("Session Sweet Spot", "45-min sessions have highest completion", "checkmark.seal.fill", VoltisTheme.accentGreen),
        ]
    }
}

#Preview {
    StatsPage()
}
