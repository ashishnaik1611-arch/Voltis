//
//  ProfileInfoSection.swift
//  Voltis
//

import SwiftUI

struct ProfileInfoSection: View {

    @Binding var fullName: String
    @Binding var username: String
    @Binding var email: String
    @Binding var phoneNumber: String

    @Environment(\.colorScheme)
    private var colorScheme

    let onSave: () -> Void

    var body: some View {

        VStack(alignment: .leading, spacing: 12) {

            Text("Personal Info")
                .font(.headline)
                .padding(.horizontal, 4)

            VStack(spacing: 8) {

                ProfileInputRow(
                    title: "Full Name",
                    icon: "person.fill",
                    text: $fullName,
                    placeholder: "Enter full name"
                )

                ProfileInputRow(
                    title: "Username",
                    icon: "at",
                    text: $username,
                    placeholder: "Choose username"
                )

                ProfileInputRow(
                    title: "Email",
                    icon: "envelope.fill",
                    text: $email,
                    placeholder: "Enter email"
                )

                ProfileInputRow(
                    title: "Phone Number",
                    icon: "phone.fill",
                    text: $phoneNumber,
                    placeholder: "Enter phone number"
                )
            }

            Button {
                onSave()
            } label: {
                Text("Save Changes")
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
