import SwiftUI

struct LoginScreen: View {

    @State private var email = ""
    @State private var password = ""
    @State private var navigateToHome = false
    @State private var errorMessage = ""
    @State private var isLoading = false
    @State private var appeared = false

    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                VoltisTheme.background(colorScheme).ignoresSafeArea()

                // Top decorative blob
                Circle()
                    .fill(VoltisTheme.accentGreen.opacity(colorScheme == .dark ? 0.1 : 0.07))
                    .frame(width: 340, height: 340)
                    .offset(x: 120, y: -160)
                    .blur(radius: 60)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        Spacer().frame(height: 60)

                        // Logo + Brand
                        VStack(spacing: 16) {
                            ZStack {
                                Circle()
                                    .fill(VoltisTheme.deepGreen.opacity(colorScheme == .dark ? 0.3 : 0.08))
                                    .frame(width: 88, height: 88)

                                Image("logo")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 44, height: 44)
                                    .colorMultiply(
                                        colorScheme == .dark ? VoltisTheme.accentGreen : VoltisTheme.deepGreen
                                    )
                            }

                            VStack(spacing: 4) {
                                Text("Welcome back")
                                    .font(.system(size: 30, weight: .black, design: .rounded))
                                    .foregroundColor(VoltisTheme.primaryText(colorScheme))

                                Text("Sign in to continue your focus journey")
                                    .font(.system(size: 14, weight: .regular))
                                    .foregroundColor(VoltisTheme.secondaryText(colorScheme))
                                    .multilineTextAlignment(.center)
                            }
                        }
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 20)

                        Spacer().frame(height: 40)

                        // Form card
                        VStack(spacing: 16) {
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

                            // Forgot password
                            HStack {
                                Spacer()
                                Button("Forgot password?") { }
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(VoltisTheme.accentGreen)
                            }
                        }
                        .padding(24)
                        .voltisCard(padding: 24)
                        .padding(.horizontal, 24)
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 20)

                        Spacer().frame(height: 24)

                        // Error
                        if !errorMessage.isEmpty {
                            HStack(spacing: 8) {
                                Image(systemName: "exclamationmark.circle.fill")
                                Text(errorMessage)
                                    .font(.system(size: 13))
                            }
                            .foregroundColor(.red)
                            .padding(.horizontal, 28)
                            .transition(.opacity.combined(with: .move(edge: .top)))
                        }

                        Spacer().frame(height: 20)

                        // Login button
                        VoltisButton(title: "Sign In", action: login, isLoading: isLoading)
                            .padding(.horizontal, 24)
                            .opacity(appeared ? 1 : 0)
                            .offset(y: appeared ? 0 : 20)

                        Spacer().frame(height: 16)

                        // Divider
                        HStack(spacing: 16) {
                            Rectangle()
                                .fill(VoltisTheme.cardBorder(colorScheme))
                                .frame(height: 1)
                            Text("or")
                                .font(.system(size: 12))
                                .foregroundColor(VoltisTheme.secondaryText(colorScheme))
                            Rectangle()
                                .fill(VoltisTheme.cardBorder(colorScheme))
                                .frame(height: 1)
                        }
                        .padding(.horizontal, 24)

                        Spacer().frame(height: 16)

                        // Sign up link
                        NavigationLink {
                            SignupScreen()
                        } label: {
                            HStack(spacing: 4) {
                                Text("Don't have an account?")
                                    .foregroundColor(VoltisTheme.secondaryText(colorScheme))
                                Text("Sign Up")
                                    .foregroundColor(VoltisTheme.accentGreen)
                                    .fontWeight(.semibold)
                            }
                            .font(.system(size: 14))
                        }

                        Spacer().frame(height: 48)
                    }
                }
            }
            .navigationBarHidden(true)
            .navigationDestination(isPresented: $navigateToHome) {
                HomeView()
                    .navigationBarBackButtonHidden(true)
            }
            .onAppear {
                withAnimation(.spring(response: 0.6).delay(0.1)) {
                    appeared = true
                }
            }
        }
    }

    // MARK: Login Function
    func login() {
        guard !email.isEmpty, !password.isEmpty else {
            withAnimation { errorMessage = "Please fill in all fields." }
            return
        }
        isLoading = true
        errorMessage = ""

        guard let url = URL(string: "\(AppConfig.apiBaseURL)/auth/login") else {
            errorMessage = "Invalid URL"; isLoading = false; return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: ["email": email, "password": password])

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
                if let token = json["token"] as? String,
                   let user = json["user"] as? [String: Any] {
                    UserDefaults.standard.set(token, forKey: "jwt")
                    UserCache.shared.save(
                        fullName:    user["full_name"]    as? String ?? "",
                        username:    user["username"]     as? String ?? "",
                        email:       user["email"]        as? String ?? "",
                        phoneNumber: user["phone_number"] as? String ?? ""
                    )
                    errorMessage = ""
                    navigateToHome = true
                } else {
                    withAnimation { errorMessage = json["message"] as? String ?? "Login failed" }
                }
            }
        }.resume()
    }
}

#Preview {
    LoginScreen()
}
