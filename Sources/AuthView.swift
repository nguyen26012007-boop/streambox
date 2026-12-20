import SwiftUI

/// Màn hình Đăng nhập / Đăng ký chuẩn Netflix iOS 100%:
/// Nền đen thuần #000000, chữ LYCUTE đỏ góc trái, ô nhập màu than #333333 bo 5pt, nút đỏ Netflix #E50914.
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
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 0) {
                // Top Bar chuẩn Netflix Sign In
                HStack {
                    Text("LYCUTE")
                        .font(.lcPosterTitle(28))
                        .foregroundColor(.lcRed)
                        .tracking(1.6)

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
                        .font(.lcSemiBold(12.5))
                        .foregroundColor(.white.opacity(0.85))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color(hex: "1C1C1C"))
                        .cornerRadius(4)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 18) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(mode == .login ? l10n.loginTab : l10n.registerTab)
                                .font(.lcBold(28))
                                .foregroundColor(.white)
                            Text(mode == .login ? l10n.loginSubtitle : l10n.registerSubtitle)
                                .font(.lcRegular(13.5))
                                .foregroundColor(Color.lcMuted)
                        }
                        .padding(.top, 44)

                        VStack(spacing: 14) {
                            TextField(l10n.usernamePlaceholder, text: $username)
                                .font(.lcRegular(15.5))
                                .foregroundColor(.white)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .padding(.horizontal, 16)
                                .frame(height: 54)
                                .background(Color(hex: "333333"))
                                .cornerRadius(5)

                            HStack {
                                if showPassword {
                                    TextField(l10n.passwordPlaceholder, text: $password)
                                        .font(.lcRegular(15.5))
                                        .foregroundColor(.white)
                                        .textInputAutocapitalization(.never)
                                        .autocorrectionDisabled()
                                } else {
                                    SecureField(l10n.passwordPlaceholder, text: $password)
                                        .font(.lcRegular(15.5))
                                        .foregroundColor(.white)
                                        .textInputAutocapitalization(.never)
                                        .autocorrectionDisabled()
                                }
                                Button {
                                    showPassword.toggle()
                                } label: {
                                    Text(showPassword
                                         ? (store.language == .vi ? "ẨN" : "HIDE")
                                         : (store.language == .vi ? "HIỆN" : "SHOW"))
                                        .font(.lcSemiBold(12))
                                        .foregroundColor(Color(hex: "B3B3B3"))
                                }
                            }
                            .padding(.horizontal, 16)
                            .frame(height: 54)
                            .background(Color(hex: "333333"))
                            .cornerRadius(5)

                            if mode == .register {
                                HStack(alignment: .top, spacing: 8) {
                                    Image(systemName: "checkmark.shield")
                                        .foregroundColor(.orange)
                                    Text(l10n.registerNote)
                                        .font(.lcRegular(12.5))
                                        .foregroundColor(Color.lcMuted)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }

                        if let msg = statusMessage {
                            HStack(alignment: .top, spacing: 8) {
                                Image(systemName: isSuccess ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                                    .foregroundColor(isSuccess ? .green : .lcRed)
                                Text(msg)
                                    .font(.lcRegular(13))
                                    .foregroundColor(isSuccess ? .green : .white)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(12)
                            .background((isSuccess ? Color.green : Color.lcRed).opacity(0.18))
                            .cornerRadius(5)
                        }

                        Button(action: submit) {
                            Text(mode == .login ? l10n.loginTab : l10n.submitRegister)
                                .font(.lcBold(16))
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(Color.lcRed)
                                .foregroundColor(.white)
                                .cornerRadius(5)
                        }
                        .buttonStyle(LiquidGlassPressStyle())
                        .padding(.top, 6)

                        Button {
                            withAnimation(.easeInOut(duration: 0.15)) {
                                mode = (mode == .login) ? .register : .login
                                statusMessage = nil
                            }
                        } label: {
                            HStack(spacing: 4) {
                                Text(mode == .login
                                     ? (store.language == .vi ? "Bạn mới sử dụng LyCute?" : "New to LyCute?")
                                     : (store.language == .vi ? "Đã có tài khoản?" : "Already have an account?"))
                                    .foregroundColor(Color.lcMuted)
                                Text(mode == .login ? l10n.registerTab : l10n.loginTab)
                                    .foregroundColor(.white)
                                    .font(.lcSemiBold(14))
                            }
                            .font(.lcRegular(14))
                            .frame(maxWidth: .infinity)
                            .padding(.top, 10)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 32)
                }
            }
        }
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
