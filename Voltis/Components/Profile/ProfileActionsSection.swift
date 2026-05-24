//
//  ProfileActionsSection.swift
//  Voltis
//

import SwiftUI

struct ProfileActionsSection: View {

    let successMessage: String
    let errorMessage: String

    let onLogout: () -> Void
    let onDeleteTap: () -> Void

    var body: some View {

        VStack(spacing: 12) {

            if !successMessage.isEmpty {
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                    Text(successMessage)
                }
                .font(.subheadline)
                .foregroundStyle(.green)
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(.green.opacity(0.1))
                )
            }

            if !errorMessage.isEmpty {
                HStack(spacing: 8) {
                    Image(systemName: "exclamationmark.circle.fill")
                    Text(errorMessage)
                }
                .font(.subheadline)
                .foregroundStyle(.red)
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(.red.opacity(0.1))
                )
            }

            Button {
                onLogout()
            } label: {
                HStack {
                    Image(systemName: "arrow.right.square.fill")
                    Text("Logout")
                        .font(.headline)
                }
                .foregroundStyle(.primary)
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(.secondary.opacity(0.1))
                )
            }

            Button {
                onDeleteTap()
            } label: {
                HStack {
                    Image(systemName: "trash.fill")
                    Text("Delete Account")
                        .font(.headline)
                }
                .foregroundStyle(.red)
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color.red.opacity(0.5), lineWidth: 1.5)
                )
            }
        }
    }
}
