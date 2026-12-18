import SwiftUI

struct AuthView: View {
    enum Mode: String, CaseIterable {
        case login = "Đăng nhập"
        case register = "Đăng ký"
    }

    @EnvironmentObject var store: Store
    @State private var mode: Mode = .login
    @State private var username = ""
    @State private var password = ""
    @State private var showPassword = false
    @State private var statusMessage: String?
    @State private var isSuccess = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                VStack(spacing: 8) {
                    Text("STREAMBOX")
                        .font(.system(size: 36, weight: .black, design: .default))
                        .foregroundColor(.sbRed)
                        .tracking(2)
                    Text(mode == .login ? "Đăng nhập để xem phim" : "Tạo tài khoản mới (cần Admin duyệt)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.top, 48)

                Picker("Chế độ", selection: $mode) {
                    ForEach(Mode.allCases, id: \.self) { m in
                        Text(m.rawValue).tag(m)
                    }
                }
                .pickerStyle(.segmented)
                .onChange(of: mode) { _ in
                    statusMessage = nil
                }

                VStack(spacing: 14) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Tên đăng nhập")
                            .font(.caption.bold())
                            .foregroundColor(.secondary)
                        TextField("Nhập username...", text: $username)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .padding(12)
                            .background(Color.sbSurface)
                            .cornerRadius(8)
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Mật khẩu")
                            .font(.caption.bold())
                            .foregroundColor(.secondary)
                        HStack {
                            if showPassword {
                                TextField("Nhập mật khẩu...", text: $password)
                                    .textInputAutocapitalization(.never)
                                    .autocorrectionDisabled()
                            } else {
                                SecureField("Nhập mật khẩu...", text: $password)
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
                        .padding(12)
                        .background(Color.sbSurface)
                        .cornerRadius(8)
                    }

                    if mode == .register {
                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: "checkmark.shield")
                                .foregroundColor(.orange)
                            Text("Chỉ cần nhập username và mật khẩu. Tài khoản sẽ ở trạng thái Chờ duyệt cho đến khi Admin phê duyệt.")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, 2)
                    }
                }

                if let msg = statusMessage {
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: isSuccess ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                            .foregroundColor(isSuccess ? .green : .sbRed)
                        Text(msg)
                            .font(.footnote)
                            .foregroundColor(isSuccess ? .green : .white)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .background((isSuccess ? Color.green : Color.sbRed).opacity(0.16))
                    .cornerRadius(8)
                }

                Button(action: submit) {
                    Text(mode == .login ? "Đăng nhập" : "Gửi yêu cầu tạo tài khoản")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color.sbRed)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                }

                if store.isUsingDefaultAdminPassword {
                    VStack(spacing: 4) {
                        Text("Tài khoản Admin mặc định")
                            .font(.caption.bold())
                            .foregroundColor(.secondary)
                        Text("Username: admin  •  Mật khẩu: admin123")
                            .font(.caption.monospaced())
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 8)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 32)
        }
        .background(Color.sbBackground.ignoresSafeArea())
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
