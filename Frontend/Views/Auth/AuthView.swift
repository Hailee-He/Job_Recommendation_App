import SwiftUI

/// Top-level auth screen: a small segmented control that swaps between
/// the LoginView and the RegisterView. Branding lives here so both forms
/// share the same hero header.
struct AuthView: View {

    enum Mode: String, CaseIterable, Identifiable {
        case login    = "Sign In"
        case register = "Sign Up"
        var id: String { rawValue }
    }

    @State private var mode: Mode = .login

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                // Hero
                VStack(spacing: 6) {
                    Image(systemName: "briefcase.fill")
                        .font(.system(size: 56))
                        .foregroundStyle(LinearGradient(
                            colors: [.blue, .purple],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ))
                    Text("JobRecApp")
                        .font(.largeTitle).bold()
                    Text("Find jobs that match your skills")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.top, 40)

                // Mode picker
                Picker("Mode", selection: $mode) {
                    ForEach(Mode.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                // Form
                Group {
                    switch mode {
                    case .login:    LoginView()
                    case .register: RegisterView()
                    }
                }
                .transition(.opacity)
                .animation(.easeInOut(duration: 0.15), value: mode)

                Spacer(minLength: 0)
            }
            .padding(.bottom, 24)
        }
    }
}

#Preview {
    AuthView().environmentObject(AppState())
}
