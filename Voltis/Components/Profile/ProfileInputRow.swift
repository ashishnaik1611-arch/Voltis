//
//  ProfileInputRow.swift
//  Voltis
//

import SwiftUI

struct ProfileInputRow: View {

    let title: String
    let icon: String

    @Binding var text: String

    let placeholder: String

    var body: some View {

        HStack(spacing: 12) {

            Image(systemName: icon)
                .foregroundStyle(.secondary)
                .frame(width: 20)

            VStack(alignment: .leading, spacing: 2) {

                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                TextField(placeholder, text: $text)
                    .font(.body)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(.secondary.opacity(0.08))
        )
    }
}
