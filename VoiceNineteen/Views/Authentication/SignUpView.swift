//
//  SignUpView.swift
//  VoiceNineteen
//
//  Sign up screen UI
//

import SwiftUI

struct SignUpView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var authViewModel: AuthViewModel

    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""

    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 24) {
                // Close button
                HStack {
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.white.opacity(0.8))
                    }
                    .padding()
                }

                Spacer()

                // Title
                VStack(spacing: 8) {
                    Text("Create Account")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)

                    Text("Join thousands of users")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.8))
                }
                .padding(.bottom, 32)

                // Sign up form
                VStack(spacing: 16) {
                    CustomTextField(
                        placeholder: "Full Name",
                        text: $name,
                        icon: "person.fill"
                    )

                    CustomTextField(
                        placeholder: "Email",
                        text: $email,
                        icon: "envelope.fill"
                    )
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)

                    CustomTextField(
                        placeholder: "Password",
                        text: $password,
                        icon: "lock.fill",
                        isSecure: true
                    )

                    CustomTextField(
                        placeholder: "Confirm Password",
                        text: $confirmPassword,
                        icon: "lock.fill",
                        isSecure: true
                    )
                }
                .padding(.horizontal, 32)

                // Error message
                if let error = authViewModel.errorMessage {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.red)
                        .padding(.horizontal, 32)
                }

                // Password match warning
                if !confirmPassword.isEmpty && password != confirmPassword {
                    Text("Passwords don't match")
                        .font(.caption)
                        .foregroundColor(.red)
                        .padding(.horizontal, 32)
                }

                // Sign up button
                Button {
                    Task {
                        await authViewModel.signUp(email: email, password: password, name: name)
                    }
                } label: {
                    HStack {
                        if authViewModel.isLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        } else {
                            Text("Create Account")
                                .fontWeight(.semibold)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(Color.white)
                    .foregroundColor(Color(hex: "667eea"))
                    .cornerRadius(16)
                }
                .disabled(
                    authViewModel.isLoading ||
                    name.isEmpty ||
                    email.isEmpty ||
                    password.isEmpty ||
                    password != confirmPassword
                )
                .padding(.horizontal, 32)
                .padding(.top, 8)

                Spacer()

                // Terms text
                Text("By signing up, you agree to our Terms of Service and Privacy Policy")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                    .padding(.bottom, 32)
            }
        }
    }
}

#Preview {
    SignUpView()
        .environmentObject(AuthViewModel())
}
