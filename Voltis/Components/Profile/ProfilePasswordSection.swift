//
//  ProfilePasswordSection.swift
//  Voltis
//

import SwiftUI

struct ProfilePasswordSection: View {

    @Binding var currentPassword: String
    @Binding var newPassword: String

    @Environment(\.colorScheme)
    private var colorScheme

    let onUpdate: () -> Void

    var body: some View {

        VStack(alignment: .leading, spacing: 12) {

            Text("Security")
                .font(.headline)
                .padding(.horizontal, 4)

            VStack(spacing: 8) {

                HStack(spacing: 12) {

                    Image(systemName: "lock.fill")
                        .foregroundStyle(.secondary)
                        .frame(width: 20)

                    SecureField("Current Password", text: $currentPassword)
                        .font(.body)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(.secondary.opacity(0.08))
                )

                HStack(spacing: 12) {

                    Image(systemName: "lock.rotation")
                        .foregroundStyle(.secondary)
                        .frame(width: 20)

                    SecureField("New Password", text: $newPassword)
                        .font(.body)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(.secondary.opacity(0.08))
                )
            }

            Button {
                onUpdate()
            } label: {
                Text("Update Password")
                    .font(.headline)
                    .foregroundStyle(
                        colorScheme == .dark
                        ? Color.black
                        : Color.white
                    )
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        colorScheme == .dark
                        ? Color.white
                        : Color.black
                    )
                    .cornerRadius(14)
            }
        }
    }
}
