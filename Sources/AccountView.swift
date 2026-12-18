import SwiftUI

/// Màn hình Chỉnh sửa hồ sơ & Cài đặt — giống ảnh #6:
/// - Avatar lớn kèm nút bút chỉnh sửa
/// - Ô Tên hồ sơ viền mảnh
/// - Các thẻ cài đặt bo tròn tối: 5 Logo ứng dụng (đổi trực tiếp icon app), Ngôn ngữ Tiếng Việt / English,
///   Âm thanh & phụ đề, Khóa hồ sơ, Kiểm soát cha mẹ, Toggle Tự động phát, Đổi mật khẩu, Quản trị Admin, Đăng xuất.
struct AccountView: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss

    let onOpenAdmin: () -> Void

    @State private var displayName: String = ""
    @State private var selectedAvatar: AvatarPreset = .noir
    @State private var autoplayNext: Bool = true
    @State private var autoplayPreviews: Bool = true
    @State private var audioSubPref: String = "Tiếng Việt, English"
    @State private var profilePIN: String = ""

    @State private var showAvatarPicker = false
    @State private var showIconPicker = false
    @State private var showLanguagePicker = false
    @State private var showAudioSubPicker = false
    @State private var showPinEditor = false
    @State private var showChangePassword = false

    @State private var oldPassword = ""
    @State private var newPassword = ""
    @State private var passwordMessage: String?
    @State private var passwordSuccess = false
    @State private var iconError: String?

    var body: some View {
        let l10n = store.l10n
        ZStack {
            Color(hex: "111111").ignoresSafeArea()

            VStack(spacing: 0) {
                // Header: Chỉnh sửa hồ sơ + nút tròn trắng ✓ góc phải (Ảnh #6)
                ZStack {
                    Text(l10n.editProfile)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)

                    HStack {
                        Spacer()
                        Button {
                            saveProfile()
                            dismiss()
                        } label: {
                            Image(systemName: "checkmark")
                                .font(.system(size: 17, weight: .bold))
                                .foregroundColor(.black)
                                .frame(width: 40, height: 40)
                                .background(Color.white)
                                .clipShape(Circle())
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 14)
                .padding(.bottom, 12)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 14) {
                        // Avatar lớn giữa màn hình + nút bút trắng (Ảnh #6)
                        Button {
                            showAvatarPicker = true
                        } label: {
                            ZStack(alignment: .bottomTrailing) {
                                ProfileAvatarView(preset: selectedAvatar, size: 102, cornerRadius: 14)
                                Image(systemName: "pencil")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(.black)
                                    .frame(width: 32, height: 32)
                                    .background(Color.white)
                                    .clipShape(Circle())
                                    .shadow(radius: 4)
                                    .offset(x: 6, y: 6)
                            }
                        }
                        .buttonStyle(.plain)
                        .padding(.top, 8)
                        .padding(.bottom, 6)

                        // Ô nhập Tên hồ sơ viền tối (Ảnh #6)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(l10n.profileName)
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.6))
                            TextField(l10n.profileName, text: $displayName)
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.white)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(Color(hex: "161616"))
                        .cornerRadius(10)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.white.opacity(0.28), lineWidth: 1)
                        )
                        .padding(.horizontal, 28)
                        .padding(.bottom, 6)

                        // 1. BIỂU TƯỢNG ỨNG DỤNG (5 LOGO)
                        settingRowCard(
                            title: l10n.appIconTitle,
                            subtitle: store.appIcon.displayName(store.language),
                            action: { showIconPicker = true }
                        ) {
                            LyCuteBrandIcon(icon: store.appIcon, size: 28)
                        }

                        // 2. NGÔN NGỮ HIỂN THỊ (TIẾNG VIỆT / ENGLISH) — Ảnh #6
                        settingRowCard(
                            title: l10n.displayLanguage,
                            subtitle: store.language.displayName,
                            action: { showLanguagePicker = true }
                        ) {
                            Image(systemName: "character.book.closed")
                                .font(.system(size: 20))
                                .foregroundColor(.white)
                                .frame(width: 28)
                        }

                        // 3. ÂM THANH VÀ PHỤ ĐỀ — Ảnh #6
                        settingRowCard(
                            title: l10n.audioAndSubsSetting,
                            subtitle: audioSubPref,
                            action: { showAudioSubPicker = true }
                        ) {
                            Image(systemName: "captions.bubble")
                                .font(.system(size: 20))
                                .foregroundColor(.white)
                                .frame(width: 28)
                        }

                        // 4. TÍNH NĂNG KIỂM SOÁT CỦA CHA MẸ — Ảnh #6
                        settingRowCard(
                            title: l10n.parentalControls,
                            subtitle: l10n.unrestricted,
                            action: {}
                        ) {
                            Image(systemName: "exclamationmark.octagon")
                                .font(.system(size: 20))
                                .foregroundColor(.white)
                                .frame(width: 28)
                        }

                        // 5. KHÓA HỒ SƠ (PIN 4 SỐ) — Ảnh #6
                        settingRowCard(
                            title: l10n.profileLock,
                            subtitle: profilePIN.isEmpty ? l10n.profileLockSubtitleOff : l10n.profileLockSubtitleOn,
                            action: { showPinEditor = true }
                        ) {
                            Image(systemName: "lock")
                                .font(.system(size: 20))
                                .foregroundColor(.white)
                                .frame(width: 28)
                        }

                        // 6. TỰ ĐỘNG PHÁT TẬP TIẾP THEO — Ảnh #6
                        toggleCard(
                            icon: "play.rectangle.on.rectangle",
                            title: l10n.autoplayNext,
                            isOn: $autoplayNext
                        )

                        // 7. TỰ ĐỘNG PHÁT BẢN XEM TRƯỚC — Ảnh #6
                        toggleCard(
                            icon: "arrow.triangle.2.circlepath.circle",
                            title: l10n.autoplayPreviews,
                            isOn: $autoplayPreviews
                        )

                        // 8. QUẢN TRỊ ADMIN (nếu là Admin)
                        if store.isAdmin {
                            settingRowCard(
                                title: l10n.adminPanel,
                                subtitle: "\(store.movies.count) \(l10n.manageMovies) • \(store.pendingAccounts.count) \(l10n.pendingApproval)",
                                action: {
                                    saveProfile()
                                    dismiss()
                                    onOpenAdmin()
                                }
                            ) {
                                Image(systemName: "shield.lefthalf.filled")
                                    .font(.system(size: 20))
                                    .foregroundColor(.lcRed)
                                    .frame(width: 28)
                            }
                        }

                        // 9. ĐỔI MẬT KHẨU
                        settingRowCard(
                            title: l10n.changePassword,
                            subtitle: "@\(store.currentUser?.username ?? "")",
                            action: {
                                oldPassword = ""
                                newPassword = ""
                                passwordMessage = nil
                                showChangePassword = true
                            }
                        ) {
                            Image(systemName: "key")
                                .font(.system(size: 19))
                                .foregroundColor(.white)
                                .frame(width: 28)
                        }

                        // 10. ĐĂNG XUẤT
                        Button {
                            dismiss()
                            store.logout()
                        } label: {
                            HStack {
                                Spacer()
                                Label(l10n.signOut, systemImage: "rectangle.portrait.and.arrow.right")
                                    .font(.headline)
                                    .foregroundColor(.lcRed)
                                Spacer()
                            }
                            .padding(.vertical, 15)
                            .background(Color(hex: "1C1C1C"))
                            .cornerRadius(12)
                        }
                        .buttonStyle(.plain)
                        .padding(.top, 6)
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 32)
                }
            }
        }
        .onAppear {
            if let user = store.currentUser {
                displayName = user.shownName
                selectedAvatar = user.avatar
                autoplayNext = user.autoplayNextEpisode
                autoplayPreviews = user.autoplayPreviews
                audioSubPref = user.preferredAudioSubtitle
                profilePIN = user.profilePIN
            }
        }
        .onDisappear {
            saveProfile()
        }
        .sheet(isPresented: $showIconPicker) {
            appIconPickerSheet(l10n)
        }
        .sheet(isPresented: $showLanguagePicker) {
            languagePickerSheet(l10n)
        }
        .sheet(isPresented: $showAvatarPicker) {
            avatarPickerSheet(l10n)
        }
        .sheet(isPresented: $showAudioSubPicker) {
            audioSubPickerSheet(l10n)
        }
        .sheet(isPresented: $showPinEditor) {
            pinEditorSheet(l10n)
        }
        .sheet(isPresented: $showChangePassword) {
            changePasswordSheet(l10n)
        }
    }

    // MARK: - Setting Card Helpers

    private func settingRowCard<Leading: View>(
        title: String,
        subtitle: String,
        action: @escaping () -> Void,
        @ViewBuilder leading: () -> Leading
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                leading()
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.white)
                    Text(subtitle)
                        .font(.system(size: 12.5))
                        .foregroundColor(.white.opacity(0.58))
                        .lineLimit(2)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white.opacity(0.6))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .liquidGlassCard(cornerRadius: 14, tint: .white, tintOpacity: 0.06, darkBackdrop: 0.46, shadowRadius: 8)
        }
        .buttonStyle(LiquidGlassPressStyle())
    }

    private func toggleCard(icon: String, title: String, isOn: Binding<Bool>) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(.white)
                .frame(width: 28)
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)
            Spacer()
            Toggle("", isOn: isOn)
                .labelsHidden()
                .tint(Color(hex: "4F6DF5"))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .liquidGlassCard(cornerRadius: 14, tint: .white, tintOpacity: 0.06, darkBackdrop: 0.46, shadowRadius: 8)
    }

    // MARK: - 5-Logo App Icon Picker Sheet

    private func appIconPickerSheet(_ l10n: L10n) -> some View {
        let columns = [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]
        return NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    Text(l10n.appIconHint)
                        .font(.footnote)
                        .foregroundColor(.white.opacity(0.7))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)

                    LazyVGrid(columns: columns, spacing: 14) {
                        ForEach(AppIconOption.allCases) { option in
                            let isSelected = store.appIcon == option
                            Button {
                                store.setAppIcon(option) { err in
                                    iconError = err
                                }
                            } label: {
                                VStack(spacing: 10) {
                                    ZStack(alignment: .topTrailing) {
                                        LyCuteBrandIcon(icon: option, size: 96)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 21, style: .continuous)
                                                    .stroke(isSelected ? Color.lcRed : Color.white.opacity(0.16), lineWidth: isSelected ? 3 : 1)
                                            )
                                        if isSelected {
                                            Image(systemName: "checkmark.circle.fill")
                                                .font(.title3)
                                                .foregroundColor(.lcRed)
                                                .background(Circle().fill(Color.white).padding(2))
                                                .offset(x: 6, y: -6)
                                        }
                                    }

                                    Text(option.displayName(store.language))
                                        .font(.subheadline.bold())
                                        .foregroundColor(.white)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Color(hex: "1B1B1B"))
                                .cornerRadius(14)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16)

                    if let err = iconError {
                        Text(err)
                            .font(.caption)
                            .foregroundColor(.orange)
                            .padding(.horizontal)
                    }
                }
                .padding(.vertical, 16)
            }
            .background(Color.lcBackground.ignoresSafeArea())
            .navigationTitle(l10n.chooseAppIcon)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(l10n.done) { showIconPicker = false }
                }
            }
        }
    }

    // MARK: - Language Picker Sheet (Tiếng Việt / English)

    private func languagePickerSheet(_ l10n: L10n) -> some View {
        NavigationStack {
            List {
                ForEach(AppLanguage.allCases) { lang in
                    Button {
                        store.setLanguage(lang)
                        showLanguagePicker = false
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(lang.displayName)
                                    .font(.headline)
                                    .foregroundColor(.white)
                                Text(lang == .vi ? "Vietnamese" : "Tiếng Anh")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            if store.language == lang {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.lcRed)
                            }
                        }
                    }
                    .listRowBackground(Color.lcSurface)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.lcBackground.ignoresSafeArea())
            .navigationTitle(l10n.displayLanguage)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(l10n.done) { showLanguagePicker = false }
                }
            }
        }
    }

    private func avatarPickerSheet(_ l10n: L10n) -> some View {
        let cols = [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())]
        return NavigationStack {
            ScrollView {
                LazyVGrid(columns: cols, spacing: 18) {
                    ForEach(AvatarPreset.allCases) { preset in
                        Button {
                            selectedAvatar = preset
                            showAvatarPicker = false
                        } label: {
                            ProfileAvatarView(preset: preset, size: 86, cornerRadius: 14)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(selectedAvatar == preset ? Color.white : Color.clear, lineWidth: 3)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(24)
            }
            .background(Color.lcBackground.ignoresSafeArea())
            .navigationTitle(l10n.chooseAvatar)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(l10n.done) { showAvatarPicker = false }
                }
            }
        }
    }

    private func audioSubPickerSheet(_ l10n: L10n) -> some View {
        let options = ["Tiếng Việt", "English", "Tiếng Việt, English"]
        return NavigationStack {
            List {
                ForEach(options, id: \.self) { opt in
                    Button {
                        audioSubPref = opt
                        showAudioSubPicker = false
                    } label: {
                        HStack {
                            Text(opt).foregroundColor(.white)
                            Spacer()
                            if audioSubPref == opt {
                                Image(systemName: "checkmark").foregroundColor(.lcRed)
                            }
                        }
                    }
                    .listRowBackground(Color.lcSurface)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.lcBackground.ignoresSafeArea())
            .navigationTitle(l10n.audioAndSubsSetting)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(l10n.done) { showAudioSubPicker = false }
                }
            }
        }
    }

    private func pinEditorSheet(_ l10n: L10n) -> some View {
        NavigationStack {
            Form {
                Section(l10n.profileLock) {
                    TextField("4-digit PIN", text: $profilePIN)
                        .keyboardType(.numberPad)
                        .onChange(of: profilePIN) { newValue in
                            let digits = newValue.filter(\.isNumber)
                            profilePIN = String(digits.prefix(4))
                        }
                    if !profilePIN.isEmpty {
                        Button(role: .destructive) {
                            profilePIN = ""
                        } label: {
                            Text(store.language == .vi ? "Tắt khóa hồ sơ" : "Remove Profile Lock")
                        }
                    }
                }
            }
            .navigationTitle(l10n.profileLock)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(l10n.done) { showPinEditor = false }
                }
            }
        }
    }

    private func changePasswordSheet(_ l10n: L10n) -> some View {
        NavigationStack {
            Form {
                Section(l10n.changePassword) {
                    SecureField(l10n.currentPassword, text: $oldPassword)
                    SecureField(l10n.newPassword, text: $newPassword)
                }
                if let msg = passwordMessage {
                    Section {
                        Text(msg).foregroundColor(passwordSuccess ? .green : .lcRed)
                    }
                }
            }
            .navigationTitle(l10n.changePassword)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(l10n.close) { showChangePassword = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(l10n.save) {
                        switch store.changeOwnPassword(oldPassword: oldPassword, newPassword: newPassword) {
                        case .success:
                            passwordSuccess = true
                            passwordMessage = store.language == .vi ? "Đã đổi mật khẩu thành công." : "Password updated successfully."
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

    private func saveProfile() {
        store.updateCurrentProfile(
            displayName: displayName,
            avatar: selectedAvatar,
            autoplayNext: autoplayNext,
            autoplayPreviews: autoplayPreviews,
            preferredAudioSubtitle: audioSubPref,
            profilePIN: profilePIN
        )
    }
}
