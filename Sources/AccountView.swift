import SwiftUI

/// Màn hình Chỉnh sửa hồ sơ & Cài đặt chuẩn Netflix iOS 100%:
/// Nền đen thuần #000000, Avatar lớn kèm nút bút, ô tên hồ sơ phẳng tối,
/// các hàng cài đặt màu #1A1A1A bo 8pt sắc nét không viền kính sáng.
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
            Color.black.ignoresSafeArea()

            VStack(spacing: 0) {
                // Header: Chỉnh sửa hồ sơ + nút Xong góc phải
                ZStack {
                    Text(l10n.editProfile)
                        .font(.lcBold(17.5))
                        .foregroundColor(.white)

                    HStack {
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(width: 36, height: 36)
                        }
                        Spacer()
                        Button {
                            saveProfile()
                            dismiss()
                        } label: {
                            Text(l10n.done)
                                .font(.lcBold(15))
                                .foregroundColor(.white)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 14)
                .padding(.bottom, 12)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 10) {
                        // Avatar lớn giữa màn hình + nút bút trắng
                        Button {
                            showAvatarPicker = true
                        } label: {
                            ZStack(alignment: .bottomTrailing) {
                                ProfileAvatarView(preset: selectedAvatar, size: 96, cornerRadius: 10)
                                Image(systemName: "pencil")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(.black)
                                    .frame(width: 30, height: 30)
                                    .background(Color.white)
                                    .clipShape(Circle())
                                    .offset(x: 6, y: 6)
                            }
                        }
                        .buttonStyle(.plain)
                        .padding(.top, 10)
                        .padding(.bottom, 8)

                        // Ô nhập Tên hồ sơ phẳng chuẩn Netflix
                        VStack(alignment: .leading, spacing: 4) {
                            Text(l10n.profileName)
                                .font(.lcRegular(11.5))
                                .foregroundColor(Color.lcMuted)
                            TextField(l10n.profileName, text: $displayName)
                                .font(.lcMedium(15.5))
                                .foregroundColor(.white)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(Color(hex: "1C1C1C"))
                        .cornerRadius(6)
                        .overlay(
                            RoundedRectangle(cornerRadius: 6)
                                .stroke(Color(hex: "3A3A3A"), lineWidth: 1)
                        )
                        .padding(.horizontal, 24)
                        .padding(.bottom, 10)

                        // 1. BIỂU TƯỢNG ỨNG DỤNG (5 LOGO)
                        settingRowCard(
                            title: l10n.appIconTitle,
                            subtitle: store.appIcon.displayName(store.language),
                            action: { showIconPicker = true }
                        ) {
                            LyCuteBrandIcon(icon: store.appIcon, size: 28)
                        }

                        // 2. NGÔN NGỮ HIỂN THỊ (TIẾNG VIỆT / ENGLISH)
                        settingRowCard(
                            title: l10n.displayLanguage,
                            subtitle: store.language.displayName,
                            action: { showLanguagePicker = true }
                        ) {
                            Image(systemName: "character.book.closed")
                                .font(.system(size: 19))
                                .foregroundColor(.white)
                                .frame(width: 28)
                        }

                        // 3. ÂM THANH VÀ PHỤ ĐỀ
                        settingRowCard(
                            title: l10n.audioAndSubsSetting,
                            subtitle: audioSubPref,
                            action: { showAudioSubPicker = true }
                        ) {
                            Image(systemName: "captions.bubble")
                                .font(.system(size: 19))
                                .foregroundColor(.white)
                                .frame(width: 28)
                        }

                        // 4. TÍNH NĂNG KIỂM SOÁT CỦA CHA MẸ
                        settingRowCard(
                            title: l10n.parentalControls,
                            subtitle: l10n.unrestricted,
                            action: {}
                        ) {
                            Image(systemName: "exclamationmark.octagon")
                                .font(.system(size: 19))
                                .foregroundColor(.white)
                                .frame(width: 28)
                        }

                        // 5. KHÓA HỒ SƠ (PIN 4 SỐ)
                        settingRowCard(
                            title: l10n.profileLock,
                            subtitle: profilePIN.isEmpty ? l10n.profileLockSubtitleOff : l10n.profileLockSubtitleOn,
                            action: { showPinEditor = true }
                        ) {
                            Image(systemName: "lock")
                                .font(.system(size: 19))
                                .foregroundColor(.white)
                                .frame(width: 28)
                        }

                        // 6. TỰ ĐỘNG PHÁT TẬP TIẾP THEO
                        toggleCard(
                            icon: "play.rectangle.on.rectangle",
                            title: l10n.autoplayNext,
                            isOn: $autoplayNext
                        )

                        // 7. TỰ ĐỘNG PHÁT BẢN XEM TRƯỚC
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
                                    .font(.system(size: 19))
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
                                .font(.system(size: 18))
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
                                    .font(.lcSemiBold(15))
                                    .foregroundColor(.white)
                                Spacer()
                            }
                            .padding(.vertical, 14)
                            .background(Color(hex: "1C1C1C"))
                            .cornerRadius(8)
                        }
                        .buttonStyle(.plain)
                        .padding(.top, 8)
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

    // MARK: - Netflix Flat Dark Setting Rows

    private func settingRowCard<Leading: View>(
        title: String,
        subtitle: String,
        action: @escaping () -> Void,
        @ViewBuilder leading: () -> Leading
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                leading()
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.lcSemiBold(15))
                        .foregroundColor(.white)
                    Text(subtitle)
                        .font(.lcRegular(12.5))
                        .foregroundColor(Color.lcMuted)
                        .lineLimit(2)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Color.lcMuted)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 13)
            .background(Color(hex: "1A1A1A"))
            .cornerRadius(8)
        }
        .buttonStyle(.plain)
    }

    private func toggleCard(icon: String, title: String, isOn: Binding<Bool>) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 19))
                .foregroundColor(.white)
                .frame(width: 28)
            Text(title)
                .font(.lcSemiBold(15))
                .foregroundColor(.white)
            Spacer()
            Toggle("", isOn: isOn)
                .labelsHidden()
                .tint(Color(hex: "2B6EF2"))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .background(Color(hex: "1A1A1A"))
        .cornerRadius(8)
    }

    // MARK: - 5-Logo App Icon Picker Sheet

    private func appIconPickerSheet(_ l10n: L10n) -> some View {
        let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
        return NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    Text(l10n.appIconHint)
                        .font(.lcRegular(13))
                        .foregroundColor(Color.lcMuted)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)

                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(AppIconOption.allCases) { option in
                            let isSelected = store.appIcon == option
                            Button {
                                store.setAppIcon(option) { err in
                                    iconError = err
                                }
                            } label: {
                                VStack(spacing: 10) {
                                    ZStack(alignment: .topTrailing) {
                                        LyCuteBrandIcon(icon: option, size: 92)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 19, style: .continuous)
                                                    .stroke(isSelected ? Color.lcRed : Color.white.opacity(0.12), lineWidth: isSelected ? 2.5 : 1)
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
                                        .font(.lcSemiBold(13.5))
                                        .foregroundColor(.white)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Color(hex: "1A1A1A"))
                                .cornerRadius(10)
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
            .background(Color.black.ignoresSafeArea())
            .navigationTitle(l10n.chooseAppIcon)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(l10n.done) { showIconPicker = false }
                        .foregroundColor(.white)
                }
            }
        }
    }

    // MARK: - Language Picker Sheet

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
                                    .font(.lcSemiBold(15.5))
                                    .foregroundColor(.white)
                                Text(lang == .vi ? "Vietnamese" : "Tiếng Anh")
                                    .font(.lcRegular(12))
                                    .foregroundColor(Color.lcMuted)
                            }
                            Spacer()
                            if store.language == lang {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.lcRed)
                            }
                        }
                    }
                    .listRowBackground(Color(hex: "141414"))
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.black.ignoresSafeArea())
            .navigationTitle(l10n.displayLanguage)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(l10n.done) { showLanguagePicker = false }
                        .foregroundColor(.white)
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
                            ProfileAvatarView(preset: preset, size: 86, cornerRadius: 10)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(selectedAvatar == preset ? Color.white : Color.clear, lineWidth: 3)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(24)
            }
            .background(Color.black.ignoresSafeArea())
            .navigationTitle(l10n.chooseAvatar)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(l10n.done) { showAvatarPicker = false }
                        .foregroundColor(.white)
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
                    .listRowBackground(Color(hex: "141414"))
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.black.ignoresSafeArea())
            .navigationTitle(l10n.audioAndSubsSetting)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(l10n.done) { showAudioSubPicker = false }
                        .foregroundColor(.white)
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
