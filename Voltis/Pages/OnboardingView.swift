import SwiftUI

// MARK: - Onboarding Data Model
struct OnboardingPage: Identifiable {
    let id = UUID()
    let icon: String
    let iconColor: Color
    let title: String
    let subtitle: String
    let description: String
    let bgIsGreen: Bool
}

// MARK: - Onboarding View
struct OnboardingView: View {

    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    @State private var currentPage = 0
    @State private var animateContent = false
    @Environment(\.colorScheme) var colorScheme

    private let pages: [OnboardingPage] = [
        OnboardingPage(
            icon: "bolt.fill",
            iconColor: VoltisTheme.accentGreen,
            title: "Deep Focus,\nAmplified.",
            subtitle: "Your focus system",
            description: "Voltis creates distraction-free environments so you enter a state of flow. Block noise, unlock your peak mental performance.",
            bgIsGreen: true
        ),
        OnboardingPage(
            icon: "shield.lefthalf.filled",
            iconColor: VoltisTheme.softGreen,
            title: "Block What\nSteals Your Time.",
            subtitle: "App blocking",
            description: "Select apps and websites that derail you. Voltis enforces hard boundaries so your intentions become actions.",
            bgIsGreen: false
        ),
        OnboardingPage(
            icon: "flame.fill",
            iconColor: Color.orange,
            title: "Streaks Build\nEmpires.",
            subtitle: "Gamification & streaks",
            description: "Earn XP, level up, and unlock achievements with every focused session. Make deep work addictive — in the best way.",
            bgIsGreen: true
        ),
        OnboardingPage(
            icon: "brain.head.profile",
            iconColor: VoltisTheme.paleGreen,
            title: "Hardcore\nDeep Work.",
            subtitle: "Flow philosophy",
            description: "Based on Cal Newport's Deep Work philosophy. Build the discipline to produce at your absolute highest level, consistently.",
            bgIsGreen: false
        ),
    ]

    var body: some View {
        ZStack {
            // Adaptive background
            pages[currentPage].bgIsGreen
                ? VoltisTheme.deepGreen.ignoresSafeArea()
                : VoltisTheme.cream.ignoresSafeArea()

            VStack(spacing: 0) {
                // Skip button
                HStack {
                    Spacer()
                    Button("Skip") {
                        finishOnboarding()
                    }
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(
                        pages[currentPage].bgIsGreen
                        ? VoltisTheme.cream.opacity(0.6)
                        : VoltisTheme.deepGreen.opacity(0.5)
                    )
                    .padding(.horizontal, 24)
                    .padding(.top, 16)
                }

                // Page content
                TabView(selection: $currentPage) {
                    ForEach(Array(pages.enumerated()), id: \.offset) { index, page in
                        OnboardingPageView(page: page, animate: currentPage == index)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.4), value: currentPage)

                // Bottom controls
                VStack(spacing: 24) {
                    // Page dots
                    HStack(spacing: 8) {
                        ForEach(0..<pages.count, id: \.self) { i in
                            Capsule()
                                .fill(
                                    i == currentPage
                                    ? (pages[currentPage].bgIsGreen ? VoltisTheme.cream : VoltisTheme.deepGreen)
                                    : (pages[currentPage].bgIsGreen ? VoltisTheme.cream.opacity(0.3) : VoltisTheme.deepGreen.opacity(0.25))
                                )
                                .frame(width: i == currentPage ? 24 : 8, height: 8)
                                .animation(.spring(response: 0.4), value: currentPage)
                        }
                    }

                    // CTA Button
                    Button {
                        if currentPage < pages.count - 1 {
                            withAnimation(.spring(response: 0.4)) {
                                currentPage += 1
                            }
                        } else {
                            finishOnboarding()
                        }
                    } label: {
                        HStack(spacing: 8) {
                            Text(currentPage < pages.count - 1 ? "Continue" : "Get Started")
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                            Image(systemName: "arrow.right")
                                .font(.system(size: 14, weight: .semibold))
                        }
                        .foregroundColor(
                            pages[currentPage].bgIsGreen ? VoltisTheme.deepGreen : VoltisTheme.cream
                        )
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(
                            RoundedRectangle(cornerRadius: VoltisTheme.radiusMD)
                                .fill(pages[currentPage].bgIsGreen ? VoltisTheme.cream : VoltisTheme.deepGreen)
                        )
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 28)
                .padding(.bottom, 48)
            }
        }
        .animation(.easeInOut(duration: 0.35), value: currentPage)
    }

    private func finishOnboarding() {
        withAnimation {
            hasSeenOnboarding = true
        }
    }
}

// MARK: - Single Onboarding Page
struct OnboardingPageView: View {
    let page: OnboardingPage
    var animate: Bool

    @State private var appeared = false

    private var isGreen: Bool { page.bgIsGreen }
    private var textColor: Color { isGreen ? VoltisTheme.cream : VoltisTheme.deepGreen }
    private var subtitleColor: Color { isGreen ? VoltisTheme.cream.opacity(0.6) : VoltisTheme.deepGreen.opacity(0.55) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer()

            // Icon illustration
            ZStack {
                // Outer ring
                Circle()
                    .fill(
                        isGreen
                        ? Color.white.opacity(0.07)
                        : VoltisTheme.deepGreen.opacity(0.06)
                    )
                    .frame(width: 180, height: 180)

                // Inner circle
                Circle()
                    .fill(
                        isGreen
                        ? Color.white.opacity(0.1)
                        : VoltisTheme.deepGreen.opacity(0.08)
                    )
                    .frame(width: 120, height: 120)

                Image(systemName: page.icon)
                    .font(.system(size: 52, weight: .medium))
                    .foregroundColor(page.iconColor)
            }
            .frame(maxWidth: .infinity)
            .offset(y: appeared ? 0 : 30)
            .opacity(appeared ? 1 : 0)

            Spacer().frame(height: 48)

            // Text content
            VStack(alignment: .leading, spacing: 12) {
                Text(page.subtitle.uppercased())
                    .font(.system(size: 11, weight: .semibold))
                    .tracking(2.5)
                    .foregroundColor(subtitleColor)

                Text(page.title)
                    .font(.system(size: 36, weight: .black, design: .rounded))
                    .foregroundColor(textColor)
                    .lineSpacing(2)

                Spacer().frame(height: 4)

                Text(page.description)
                    .font(.system(size: 15, weight: .regular))
                    .foregroundColor(subtitleColor)
                    .lineSpacing(5)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 28)
            .offset(y: appeared ? 0 : 20)
            .opacity(appeared ? 1 : 0)

            Spacer()
        }
        .onAppear {
            guard animate else { return }
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.1)) {
                appeared = true
            }
        }
        .onChange(of: animate) { _, newValue in
            if newValue {
                appeared = false
                withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.1)) {
                    appeared = true
                }
            }
        }
    }
}

#Preview {
    OnboardingView()
}
