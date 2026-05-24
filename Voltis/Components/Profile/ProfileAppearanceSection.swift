//
//  ProfileAppearanceSection.swift
//  Voltis
//

import SwiftUI

struct ProfileAppearanceSection: View {

    @AppStorage("isDarkMode") private var isDarkMode = false

    var body: some View {

        VStack(alignment: .leading, spacing: 16) {

            Text("Appearance")
                .font(.headline)

            Toggle(isOn: $isDarkMode) {

                HStack {

                    Image(systemName: isDarkMode ? "moon.fill" : "sun.max.fill")

                    Text(isDarkMode ? "Dark Mode" : "Light Mode")
                }
            }
        }
        .padding()
        .background(.secondary.opacity(0.15))
        .cornerRadius(16)
    }
}
