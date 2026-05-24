import SwiftUI

struct SignupScreen: View {

    @State private var fullName = ""
    @State private var username = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var errorMessage = ""
    @State private var successMessage = ""
    @State private var isLoading = false
    @State private var appeared = false

    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        ZStack {
            VoltisTheme.background(colorScheme).ignoresSafeArea()

            // Decorative
            Circle()
                .fill(VoltisTheme.softGreen.opacity(colorScheme == .dark ? 0.09 : 0.06))
                .frame(width: 300, height: 300)
                .offset(x: -100, y: -200)
                .blur(radius: 60)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    Spacer().frame(height: 16)

                    // Back + Header
                    HStack {
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "arrow.left")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(VoltisTheme.primaryText(colorScheme))
                                .frame(width: 40, height: 40)
                                .background(VoltisTheme.surface(colorScheme))
                                .clipShape(Circle())
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 24)

                    Spacer().frame(height: 28)

                    // Heading
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Create Account")
                            .font(.system(size: 32, weight: .black, design: .rounded))
                            .foregroundColor(VoltisTheme.primaryText(colorScheme))

                        Text("Start your focus journey today")
                            .font(.system(size: 14))
                            .foregroundColor(VoltisTheme.secondaryText(colorScheme))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 24)
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 16)

                    Spacer().frame(height: 32)

                    // Form
                    VStack(spacing: 14) {
                        VoltisTextField(
                            placeholder: "Full name",
                            text: $fullName,
                            icon: "person"
                        )

                        VoltisTextField(
                            placeholder: "Username",
                            text: $username,
                            icon: "at"
                        )

                        VoltisTextField(
                            placeholder: "Email address",
                            text: $email,
                            icon: "envelope",
                            keyboardType: .emailAddress
                        )

                        VoltisTextField(
                            placeholder: "Password",
                            text: $password,
                            isSecure: true,
                            icon: "lock"
                        )

                        VoltisTextField(
                            placeholder: "Confirm password",
                            text: $confirmPassword,
                            isSecure: true,
                            icon: "lock.shield"
                        )

                        // Password strength hint
                        if !password.isEmpty {
                            PasswordStrengthView(password: password)
                        }
                    }
                    .padding(24)
                    .voltisCard(padding: 24)
                    .padding(.horizontal, 24)
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 16)

                    Spacer().frame(height: 20)

                    // Error / Success
                    if !errorMessage.isEmpty {
                        HStack(spacing: 8) {
                            Image(systemName: "exclamationmark.circle.fill")
                            Text(errorMessage).font(.system(size: 13))
                        }
                        .foregroundColor(.red)
                        .padding(.horizontal, 28)
                        .transition(.opacity)
                    }

                    if !successMessage.isEmpty {
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark.circle.fill")
                            Text(successMessage).font(.system(size: 13))
                        }
                        .foregroundColor(VoltisTheme.accentGreen)
                        .padding(.horizontal, 28)
                        .transition(.opacity)
                    }

                    Spacer().frame(height: 20)

                    // CTA
                    VoltisButton(title: "Create Account", action: signup, isLoading: isLoading)
                        .padding(.horizontal, 24)
                        .opacity(appeared ? 1 : 0)

                    Spacer().frame(height: 20)

                    // Terms
                    Text("By creating an account, you agree to our\nTerms of Service and Privacy Policy")
                        .font(.system(size: 11))
                        .foregroundColor(VoltisTheme.secondaryText(colorScheme).opacity(0.7))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)

                    Spacer().frame(height: 48)
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            withAnimation(.spring(response: 0.6).delay(0.05)) {
                appeared = true
            }
        }
    }

    // MARK: Signup
    func signup() {
        guard !fullName.isEmpty, !email.isEmpty, !password.isEmpty else {
            withAnimation { errorMessage = "Please fill in all fields." }
            return
        }
        guard password == confirmPassword else {
            withAnimation { errorMessage = "Passwords do not match." }
            return
        }
        isLoading = true
        errorMessage = ""

        guard let url = URL(string: "\(AppConfig.apiBaseURL)/auth/signup") else {
            errorMessage = "Invalid URL"; isLoading = false; return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: [
            "full_name": fullName,
            "username": username,
            "email": email,
            "password": password
        ])

        URLSession.shared.dataTask(with: request) { data, _, error in
            DispatchQueue.main.async {
                isLoading = false
                if let error = error {
                    withAnimation { errorMessage = error.localizedDescription }
                    return
                }
                guard let data = data,
                      let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
                else {
                    withAnimation { errorMessage = "Invalid response" }
                    return
                }
                if json["user"] != nil {
                    withAnimation { successMessage = "Account created! Signing you in…" }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                        dismiss()
                    }
                } else {
                    withAnimation { errorMessage = json["message"] as? String ?? "Signup failed" }
                }
            }
        }.resume()
    }
}

// MARK: - Password Strength View
struct PasswordStrengthView: View {
    let password: String

    private var strength: Int {
        var s = 0
        if password.count >= 8 { s += 1 }
        if password.rangeOfCharacter(from: .uppercaseLetters) != nil { s += 1 }
        if password.rangeOfCharacter(from: .decimalDigits) != nil { s += 1 }
        if password.rangeOfCharacter(from: .punctuationCharacters) != nil { s += 1 }
        return s
    }

    private var label: String {
        switch strength {
        case 0, 1: return "Weak"
        case 2, 3: return "Good"
        default:   return "Strong"
        }
    }

    private var color: Color {
        switch strength {
        case 0, 1: return .red
        case 2, 3: return .orange
        default:   return VoltisTheme.accentGreen
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 4) {
                ForEach(0..<4) { i in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(i < strength ? color : Color.gray.opacity(0.2))
                        .frame(maxWidth: .infinity)
                        .frame(height: 4)
                }
            }
            Text("Password strength: \(label)")
                .font(.system(size: 11))
                .foregroundColor(color)
        }
        .animation(.easeInOut(duration: 0.2), value: strength)
    }
}

#Preview {
    NavigationStack {
        SignupScreen()
    }
}
