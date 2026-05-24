//
//  ProfileHero.swift
//  Voltis
//

import SwiftUI

struct ProfileHero: View {

    let fullName: String
    let email: String

    var body: some View {

        VStack(spacing: 12) {

            ZStack {

                Circle()
                    .fill(.secondary.opacity(0.15))
                    .frame(width: 100, height: 100)

                Image(systemName: "person.fill")
                    .font(.system(size: 44))
                    .foregroundStyle(.secondary)
            }

            VStack(spacing: 4) {

                Text(fullName.isEmpty ? "Your Name" : fullName)
                    .font(.title2)
                    .fontWeight(.bold)

                Text(email.isEmpty ? "your@email.com" : email)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.secondary.opacity(0.08))
        )
    }
}
