import SwiftUI

struct AuthView: View {
    enum Mode {
        case login
        case register
    }

    @EnvironmentObject var store: Store
    @State private var mode: Mode = .login
    @State private var username = ""
    @State private var password = ""
    @State private var showPassword = false
    @State private var statusMessage: String?
    @State private var isSuccess = false

    var body: some View {
        let l10n = store.l10n
        ScrollView {
            VStack(spacing: 22) {
                // Thanh đổi ngôn ngữ nhanh góc trên phải
                HStack {
                    Spacer()
                    Menu {
                        ForEach(AppLanguage.allCases) { lang in
                            Button {
                                store.setLanguage(lang)
                            } label: {
                                HStack {
                                    Text(lang.displayName)
                                    if store.language == lang {
                                        Image(systemName: "checkmark")
                                    }
                                }
                            }
                        }
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: "globe")
                            Text(store.language.displayName)
                        }
                        .font(.caption.bold())
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .liquidGlassCapsule(tint: .white, tintOpacity: 0.09, darkBackdrop: 0.4, shadowRadius: 6)
                    }
                }
                .padding(.top, 12)

                VStack(spacing: 12) {
                    LyCuteBrandIcon(icon: store.appIcon, size: 74)
                        .shadow(color: Color.lcRed.opacity(0.4), radius: 14, x: 0, y: 6)

                    Text("LYCUTE")
                        .font(.system(size: 34, weight: .black))
                        .foregroundColor(.lcRed)
                        .tracking(3)

                    Text(mode == .login ? l10n.loginSubtitle : l10n.registerSubtitle)
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 14)

                Picker("", selection: $mode) {
                    Text(l10n.loginTab).tag(Mode.login)
                    Text(l10n.registerTab).tag(Mode.register)
                }
                .pickerStyle(.segmented)
                .onChange(of: mode) { _ in
                    statusMessage = nil
                }

                VStack(spacing: 14) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(l10n.usernameLabel)
                            .font(.caption.bold())
                            .foregroundColor(.white.opacity(0.65))
                        TextField(l10n.usernamePlaceholder, text: $username)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .padding(13)
                            .background(Color.lcSurface)
                            .cornerRadius(10)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(Color.white.opacity(0.12), lineWidth: 0.8)
                            )
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text(l10n.passwordLabel)
                            .font(.caption.bold())
                            .foregroundColor(.white.opacity(0.65))
                        HStack {
                            if showPassword {
                                TextField(l10n.passwordPlaceholder, text: $password)
                                    .textInputAutocapitalization(.never)
                                    .autocorrectionDisabled()
                            } else {
                                SecureField(l10n.passwordPlaceholder, text: $password)
                                    .textInputAutocapitalization(.never)
                                    .autocorrectionDisabled()
                            }
                            Button {
                                showPassword.toggle()
                            } label: {
                                Image(systemName: showPassword ? "eye.slash" : "eye")
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(13)
                        .background(Color.lcSurface)
                        .cornerRadius(10)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.white.opacity(0.12), lineWidth: 0.8)
                        )
                    }

                    if mode == .register {
                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: "checkmark.shield")
                                .foregroundColor(.orange)
                            Text(l10n.registerNote)
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.7))
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, 2)
                    }
                }

                if let msg = statusMessage {
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: isSuccess ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                            .foregroundColor(isSuccess ? .green : .lcRed)
                        Text(msg)
                            .font(.footnote)
                            .foregroundColor(isSuccess ? .green : .white)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .background((isSuccess ? Color.green : Color.lcRed).opacity(0.18))
                    .cornerRadius(10)
                }

                Button(action: submit) {
                    Text(mode == .login ? l10n.loginTab : l10n.submitRegister)
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color.lcRed)
                        .foregroundColor(.white)
                        .clipShape(Capsule())
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 32)
        }
        .background(Color.lcBackground.ignoresSafeArea())
    }

    private func submit() {
        statusMessage = nil
        switch mode {
        case .login:
            switch store.login(username: username, password: password) {
            case .success:
                password = ""
            case .failure(let error):
                isSuccess = false
                statusMessage = error.localizedDescription
            }
        case .register:
            switch store.register(username: username, password: password) {
            case .success(let message):
                isSuccess = true
                statusMessage = message
                username = ""
                password = ""
            case .failure(let error):
                isSuccess = false
                statusMessage = error.localizedDescription
            }
        }
    }
}
