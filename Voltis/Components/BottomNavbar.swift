import SwiftUI

private struct NavTab: Identifiable {
    let id: Int
    let icon: String
    let title: String
}

struct BottomNavbar: View {

    @Binding var selectedTab: Int

    @Namespace private var tabAnimation
    @Environment(\.colorScheme) private var colorScheme

    private let tabs: [NavTab] = [
        NavTab(id: 0, icon: "house.fill",              title: "Home"),
        NavTab(id: 1, icon: "shield.lefthalf.filled",  title: "Block"),
        NavTab(id: 2, icon: "chart.bar.xaxis",         title: "Stats"),
        NavTab(id: 3, icon: "crown.fill",              title: "Achieve"),
        NavTab(id: 4, icon: "person.fill",             title: "Profile"),
    ]

    // Active tab uses accentGreen on cream bg (light) or deepGreen on cream (dark)
    private var activeIndicatorColor: Color {
        VoltisTheme.deepGreen
    }

    private var activeIconColor: Color {
        VoltisTheme.cream
    }

    private var inactiveIconColor: Color {
        colorScheme == .dark
            ? VoltisTheme.cream.opacity(0.45)
            : VoltisTheme.deepGreen.opacity(0.4)
    }

    var body: some View {
        HStack(spacing: 0) {
            ForEach(tabs) { tab in
                let isSelected = selectedTab == tab.id

                Button {
                    withAnimation(.spring(response: 0.38, dampingFraction: 0.72)) {
                        selectedTab = tab.id
                    }
                } label: {
                    ZStack {
                        // Active capsule
                        if isSelected {
                            Capsule()
                                .fill(activeIndicatorColor)
                                .matchedGeometryEffect(
                                    id: "tab-indicator",
                                    in: tabAnimation
                                )
                        }

                        HStack(spacing: 5) {
                            Image(systemName: tab.icon)
                                .font(.system(size: 14, weight: .semibold))

                            if isSelected {
                                Text(tab.title)
                                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                                    .fixedSize()
                            }
                        }
                        .foregroundStyle(isSelected ? activeIconColor : inactiveIconColor)
                        .padding(.vertical, 9)
                        .padding(.horizontal, isSelected ? 14 : 10)
                    }
                    .frame(maxWidth: isSelected ? nil : .infinity)
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity, alignment: .center)
        .frame(height: 56)
        .padding(5)
        .background(
            Capsule()
                .fill(.ultraThinMaterial)
                .overlay(
                    Capsule()
                        .stroke(
                            colorScheme == .dark
                                ? Color.white.opacity(0.08)
                                : Color.black.opacity(0.07),
                            lineWidth: 1
                        )
                )
                .shadow(
                    color: colorScheme == .dark
                        ? Color.black.opacity(0.35)
                        : Color.black.opacity(0.14),
                    radius: 28, x: 0, y: 12
                )
        )
        .padding(.horizontal, 20)
        .padding(.bottom, 20)
    }
}

#Preview {
    ZStack(alignment: .bottom) {
        VoltisTheme.cream.ignoresSafeArea()
        BottomNavbar(selectedTab: .constant(0))
    }
}
