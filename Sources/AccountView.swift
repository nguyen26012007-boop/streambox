import SwiftUI

struct AccountView: View {
    @EnvironmentObject var store: Store
    @State private var showChangePassword = false
    @State private var oldPassword = ""
    @State private var newPassword = ""
    @State private var passwordMessage: String?
    @State private var passwordSuccess = false

    var body: some View {
        List {
            if let user = store.currentUser {
                Section {
                    HStack(spacing: 14) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 10)
                                .fill(user.role == .admin ? Color.sbRed : Color.blue)
                                .frame(width: 56, height: 56)
                            Text(String(user.username.prefix(1)).uppercased())
                                .font(.title2.bold())
                                .foregroundColor(.white)
                        }
                        VStack(alignment: .leading, spacing: 4) {
                            Text(user.username)
                                .font(.title3.bold())
                            HStack(spacing: 6) {
                                Text(user.role.displayName.uppercased())
                                    .font(.caption2.bold())
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background((user.role == .admin ? Color.sbRed : Color.gray).opacity(0.3))
                                    .foregroundColor(user.role == .admin ? .sbRed : .white)
                                    .cornerRadius(4)
                                Text("Đã duyệt")
                                    .font(.caption)
                                    .foregroundColor(.green)
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }
                .listRowBackground(Color.sbSurface)

                Section("Thống kê") {
                    HStack {
                        Label("Tổng phim hiện có", systemImage: "film")
                        Spacer()
                        Text("\(store.movies.count)").foregroundColor(.secondary)
                    }
                    HStack {
                        Label("Danh sách của tôi", systemImage: "bookmark.fill")
                        Spacer()
                        Text("\(user.myList.count)").foregroundColor(.secondary)
                    }
                    if store.isAdmin {
                        HStack {
                            Label("Tài khoản chờ duyệt", systemImage: "person.badge.clock")
                            Spacer()
                            Text("\(store.pendingAccounts.count)")
                                .foregroundColor(store.pendingAccounts.isEmpty ? .secondary : .orange)
                                .bold()
                        }
                    }
                }
                .listRowBackground(Color.sbSurface)

                Section("Bảo mật") {
                    Button {
                        oldPassword = ""
                        newPassword = ""
                        passwordMessage = nil
                        showChangePassword = true
                    } label: {
                        Label("Đổi mật khẩu", systemImage: "key.fill")
                    }
                }
                .listRowBackground(Color.sbSurface)

                Section {
                    Button(role: .destructive) {
                        store.logout()
                    } label: {
                        HStack {
                            Spacer()
                            Label("Đăng xuất", systemImage: "rectangle.portrait.and.arrow.right")
                                .font(.headline)
                            Spacer()
                        }
                    }
                }
                .listRowBackground(Color.sbSurface)
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color.sbBackground.ignoresSafeArea())
        .navigationTitle("Tài khoản")
        .sheet(isPresented: $showChangePassword) {
            NavigationStack {
                Form {
                    Section("Đổi mật khẩu") {
                        SecureField("Mật khẩu hiện tại", text: $oldPassword)
                        SecureField("Mật khẩu mới (tối thiểu 4 ký tự)", text: $newPassword)
                    }
                    if let msg = passwordMessage {
                        Section {
                            Text(msg)
                                .foregroundColor(passwordSuccess ? .green : .sbRed)
                        }
                    }
                }
                .navigationTitle("Đổi mật khẩu")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Đóng") { showChangePassword = false }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Lưu") {
                            switch store.changeOwnPassword(oldPassword: oldPassword, newPassword: newPassword) {
                            case .success:
                                passwordSuccess = true
                                passwordMessage = "Đã đổi mật khẩu thành công."
                                oldPassword = ""
                                newPassword = ""
                            case .failure(let err):
                                passwordSuccess = false
                                passwordMessage = err.localizedDescription
                            }
                        }
                    }
                }
            }
        }
    }
}
