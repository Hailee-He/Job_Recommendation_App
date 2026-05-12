import SwiftUI

/// Sign-up form. Collects full name, email, password (with confirmation) and
/// calls `AppState.register`, which talks to Supabase GoTrue. The Postgres
/// trigger `handle_new_user` then creates a matching `profiles` row using the
/// `full_name` we pass in here.
struct RegisterView: View {

    @EnvironmentObject var appState: AppState

    @State private var fullName: String = ""
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var confirmPassword: String = ""

    var body: some View {
        VStack(spacing: 16) {

            TextField("Full name", text: $fullName)
                .textInputAutocapitalization(.words)
                .textFieldStyle(.roundedBorder)

            TextField("Email", text: $email)
                .textInputAutocapitalization(.never)
                .keyboardType(.emailAddress)
                .autocorrectionDisabled()
                .textFieldStyle(.roundedBorder)

            SecureField("Password (min 6 characters)", text: $password)
                .textFieldStyle(.roundedBorder)

            SecureField("Confirm password", text: $confirmPassword)
                .textFieldStyle(.roundedBorder)

            // Local validation message takes priority; otherwise show the
            // server-side error coming back from AppState.
            if let local = localValidationMessage {
                Text(local)
                    .font(.footnote).foregroundColor(.red)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else if let msg = appState.errorMessage, !msg.isEmpty {
                Text(msg)
                    .font(.footnote).foregroundColor(.red)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            Button(action: submit) {
                HStack {
                    if appState.isWorking {
                        ProgressView().tint(.white)
                    }
                    Text(appState.isWorking ? "Creating account…" : "Create Account")
                        .bold()
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(canSubmit ? Color.blue : Color.gray)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            .disabled(!canSubmit)
        }
        .padding(.horizontal)
    }

    // MARK: - Validation

    private var localValidationMessage: String? {
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        if !password.isEmpty && password.count < 6 {
            return "Password must be at least 6 characters."
        }
        if !confirmPassword.isEmpty && password != confirmPassword {
            return "Passwords do not match."
        }
        if !trimmedEmail.isEmpty && !trimmedEmail.contains("@") {
            return "Please enter a valid email."
        }
        return nil
    }

    private var canSubmit: Bool {
        !fullName.trimmingCharacters(in: .whitespaces).isEmpty &&
        !email.trimmingCharacters(in: .whitespaces).isEmpty &&
        password.count >= 6 &&
        password == confirmPassword &&
        !appState.isWorking
    }

    private func submit() {
        Task {
            await appState.register(
                email: email.trimmingCharacters(in: .whitespacesAndNewlines),
                password: password,
                fullName: fullName.trimmingCharacters(in: .whitespacesAndNewlines)
            )
        }
    }
}

#Preview {
    RegisterView().environmentObject(AppState())
}
