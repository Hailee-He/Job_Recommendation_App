import SwiftUI

/// Email + password form that calls `AppState.login`.
/// All session bookkeeping (token, profile fetch, error display) is handled
/// by AppState; this view just collects input and triggers the action.
struct LoginView: View {

    @EnvironmentObject var appState: AppState

    @State private var email: String = ""
    @State private var password: String = ""

    var body: some View {
        VStack(spacing: 16) {

            TextField("Email", text: $email)
                .textInputAutocapitalization(.never)
                .keyboardType(.emailAddress)
                .autocorrectionDisabled()
                .textFieldStyle(.roundedBorder)

            SecureField("Password", text: $password)
                .textFieldStyle(.roundedBorder)

            // Inline error from AppState. Empty when there's nothing to show.
            if let msg = appState.errorMessage, !msg.isEmpty {
                Text(msg)
                    .font(.footnote)
                    .foregroundColor(.red)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            Button(action: submit) {
                HStack {
                    if appState.isWorking {
                        ProgressView().tint(.white)
                    }
                    Text(appState.isWorking ? "Signing in…" : "Sign In")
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

    private var canSubmit: Bool {
        !email.trimmingCharacters(in: .whitespaces).isEmpty &&
        !password.isEmpty &&
        !appState.isWorking
    }

    private func submit() {
        Task {
            await appState.login(
                email: email.trimmingCharacters(in: .whitespacesAndNewlines),
                password: password
            )
        }
    }
}

#Preview {
    LoginView().environmentObject(AppState())
}
