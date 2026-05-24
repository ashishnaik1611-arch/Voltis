import SwiftUI

struct HomeView: View {

    @EnvironmentObject var focusManager: FocusManager
    @State private var selectedTab = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            // Current Screen
            Group {
                switch selectedTab {
                case 0:
                    HomePage()
                case 1:
                    BlockedAppsPage()
                        .environmentObject(focusManager)
                case 2:
                    StatsPage()
                case 3:
                    GamificationPage()
                case 4:
                    ProfilePage()
                default:
                    HomePage()
                }
            }

            // Floating Navbar
            BottomNavbar(selectedTab: $selectedTab)
        }
        .ignoresSafeArea(.keyboard)
    }
}

#Preview {
    HomeView()
}
