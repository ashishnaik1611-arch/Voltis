import SwiftUI

struct SplashView: View {

    @State private var isActive = false
    @State private var logoScale: CGFloat = 0.6
    @State private var logoOpacity: Double = 0
    @State private var titleOpacity: Double = 0
    @State private var taglineOpacity: Double = 0
    @State private var pulseScale: CGFloat = 1.0
    @State private var ringOpacity: Double = 0.6
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false

    @Environment(\.colorScheme) var colorScheme

    private var isLoggedIn: Bool {
        !(UserDefaults.standard.string(forKey: "jwt") ?? "").isEmpty
    }

    var body: some View {

        if isActive {
            if isLoggedIn {
                HomeView()
            } else if hasSeenOnboarding {
                LoginScreen()
            } else {
                OnboardingView()
            }
        } else {
            splashContent
                .onAppear { animateSplash() }
        }
    }

    // MARK: Splash Content
    private var splashContent: some View {
        ZStack {
            // Background
            VoltisTheme.deepGreen.ignoresSafeArea()

            // Decorative rings
            Circle()
                .stroke(Color.white.opacity(ringOpacity * 0.12), lineWidth: 1)
                .frame(width: 320, height: 320)
                .scaleEffect(pulseScale)

            Circle()
                .stroke(Color.white.opacity(ringOpacity * 0.07), lineWidth: 1)
                .frame(width: 440, height: 440)
                .scaleEffect(pulseScale * 1.1)

            VStack(spacing: 0) {
                Spacer()

                // Logo mark
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.08))
                        .frame(width: 120, height: 120)

                    Image("logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 64, height: 64)
                        .colorMultiply(VoltisTheme.cream)
                }
                .scaleEffect(logoScale)
                .opacity(logoOpacity)

                Spacer().frame(height: 28)

                // App name
                Text("VOLTIS")
                    .font(.system(size: 36, weight: .black, design: .rounded))
                    .tracking(8)
                    .foregroundColor(VoltisTheme.cream)
                    .opacity(titleOpacity)

                Spacer().frame(height: 10)

                // Tagline
                Text("Focus. Grow. Conquer.")
                    .font(.system(size: 14, weight: .medium))
                    .tracking(2)
                    .foregroundColor(VoltisTheme.cream.opacity(0.55))
                    .opacity(taglineOpacity)

                Spacer()

                // Loading dots
                HStack(spacing: 6) {
                    ForEach(0..<3) { i in
                        Circle()
                            .fill(VoltisTheme.cream.opacity(0.4))
                            .frame(width: 5, height: 5)
                            .scaleEffect(pulseScale)
                            .animation(
                                .easeInOut(duration: 0.6)
                                .repeatForever()
                                .delay(Double(i) * 0.18),
                                value: pulseScale
                            )
                    }
                }
                .opacity(taglineOpacity)

                Spacer().frame(height: 48)
            }
        }
    }

    // MARK: Animation Sequence
    private func animateSplash() {
        withAnimation(.spring(response: 0.7, dampingFraction: 0.65).delay(0.1)) {
            logoScale = 1.0
            logoOpacity = 1.0
        }
        withAnimation(.easeOut(duration: 0.5).delay(0.5)) {
            titleOpacity = 1.0
        }
        withAnimation(.easeOut(duration: 0.5).delay(0.75)) {
            taglineOpacity = 1.0
        }
        withAnimation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true).delay(0.8)) {
            pulseScale = 1.12
            ringOpacity = 0.4
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.4) {
            withAnimation(.easeInOut(duration: 0.4)) {
                isActive = true
            }
        }
    }
}

#Preview {
    SplashView()
}
