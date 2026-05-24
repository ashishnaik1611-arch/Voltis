import SwiftUI

struct TabBarButton: View {

    let icon: String
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {

        Button(action: action) {

            VStack(spacing: 6) {

                Image(systemName: icon)
                    .font(.system(size: 20))

                Text(title)
                    .font(.caption2)
            }
            .foregroundColor(isSelected ? .primary : .gray)
        }
    }
}