import SwiftUI

struct AdminView: View {
    enum SectionTab: String, CaseIterable {
        case movies = "Quản lý phim"
        case accounts = "Tài khoản"
    }

    struct MovieSheetItem: Identifiable {
        let id = UUID()
        let movie: Movie?
    }

    @EnvironmentObject var store: Store
    @State private var selectedTab: SectionTab = .movies
    @State private var movieSearch = ""
    @State private var movieSheet: MovieSheetItem?
    @State private var movieToDelete: Movie?
    @State private var showCreateAdmin = false
    @State private var accountErrorMessage: String?

    private var filteredMovies: [Movie] {
        let q = movieSearch.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return store.movies }
        return store.movies.filter {
            $0.title.localizedCaseInsensitiveContains(q) || $0.genre.localizedCaseInsensitiveContains(q)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            Picker("Quản trị", selection: $selectedTab) {
                Text("Phim (\(store.movies.count))").tag(SectionTab.movies)
                Text(store.pendingAccounts.isEmpty
                     ? "Tài khoản (\(store.accounts.count))"
                     : "Tài khoản (\(store.pendingAccounts.count) chờ)").tag(SectionTab.accounts)
            }
            .pickerStyle(.segmented)
            .padding()

            if selectedTab == .movies {
                moviesManagementView
            } else {
                accountsManagementView
            }
        }
        .background(Color.sbBackground.ignoresSafeArea())
        .navigationTitle("Quản trị Admin")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                if selectedTab == .movies {
                    Button {
                        movieSheet = MovieSheetItem(movie: nil)
                    } label: {
                        Label("Đăng phim", systemImage: "plus.circle.fill")
                    }
                    .tint(.sbRed)
                } else {
                    Button {
                        showCreateAdmin = true
                    } label: {
                        Label("Thêm Admin", systemImage: "person.badge.plus")
                    }
                    .tint(.sbRed)
                }
            }
        }
        .sheet(item: $movieSheet) { item in
            MovieEditorView(existingMovie: item.movie)
        }
        .sheet(isPresented: $showCreateAdmin) {
            CreateAdminSheet()
        }
        .alert("Xóa phim?", isPresented: Binding(
            get: { movieToDelete != nil },
            set: { if !$0 { movieToDelete = nil } }
        )) {
            Button("Hủy", role: .cancel) { movieToDelete = nil }
            Button("Xóa", role: .destructive) {
                if let m = movieToDelete {
                    store.deleteMovie(m.id)
                }
                movieToDelete = nil
            }
        } message: {
            Text("Bạn có chắc muốn xóa '\(movieToDelete?.title ?? "")'? Thao tác này không thể hoàn tác.")
        }
        .alert("Thông báo", isPresented: Binding(
            get: { accountErrorMessage != nil },
            set: { if !$0 { accountErrorMessage = nil } }
        )) {
            Button("OK", role: .cancel) { accountErrorMessage = nil }
        } message: {
            Text(accountErrorMessage ?? "")
        }
    }

    // MARK: - Quản lý phim

    private var moviesManagementView: some View {
        List {
            Section {
                Button {
                    movieSheet = MovieSheetItem(movie: nil)
                } label: {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(.sbRed)
                        Text("Đăng phim mới (Phim dài hoặc Phim tập)")
                            .font(.headline)
                            .foregroundColor(.white)
                    }
                }
            }
            .listRowBackground(Color.sbSurface)

            Section {
                HStack {
                    Image(systemName: "magnifyingglass").foregroundColor(.secondary)
                    TextField("Lọc nhanh tên phim, thể loại...", text: $movieSearch)
                }
            }
            .listRowBackground(Color.sbSurface)

            Section("Danh sách phim (\(filteredMovies.count))") {
                if filteredMovies.isEmpty {
                    Text("Chưa có phim nào phù hợp.")
                        .foregroundColor(.secondary)
                } else {
                    ForEach(filteredMovies) { movie in
                        HStack(spacing: 12) {
                            PosterView(movie: movie, width: 54, showBadge: false)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(movie.title)
                                    .font(.headline)
                                    .lineLimit(1)
                                HStack(spacing: 6) {
                                    Text(movie.type.shortBadge)
                                        .font(.caption2.bold())
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background((movie.type == .series ? Color.purple : Color.blue).opacity(0.3))
                                        .foregroundColor(movie.type == .series ? .purple : .cyan)
                                        .cornerRadius(4)
                                    Text("\(String(movie.year)) • \(movie.infoSummary)")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                Text(movie.genre)
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Button {
                                movieSheet = MovieSheetItem(movie: movie)
                            } label: {
                                Image(systemName: "pencil.circle.fill")
                                    .font(.title2)
                                    .foregroundColor(.white)
                            }
                            .buttonStyle(.borderless)

                            Button {
                                movieToDelete = movie
                            } label: {
                                Image(systemName: "trash.circle.fill")
                                    .font(.title2)
                                    .foregroundColor(.sbRed)
                            }
                            .buttonStyle(.borderless)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .listRowBackground(Color.sbSurface)
        }
        .scrollContentBackground(.hidden)
    }

    // MARK: - Quản lý tài khoản

    private var accountsManagementView: some View {
        List {
            Section {
                Button {
                    showCreateAdmin = true
                } label: {
                    HStack {
                        Image(systemName: "person.badge.shield.checkmark.fill")
                            .foregroundColor(.sbRed)
                        Text("Tạo thêm tài khoản Admin")
                            .font(.headline)
                            .foregroundColor(.white)
                    }
                }
            }
            .listRowBackground(Color.sbSurface)

            Section("Chờ Admin duyệt (\(store.pendingAccounts.count))") {
                if store.pendingAccounts.isEmpty {
                    Text("Không có yêu cầu đăng ký nào đang chờ duyệt.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                } else {
                    ForEach(store.pendingAccounts) { acc in
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(acc.username)
                                        .font(.headline)
                                    Text("Đăng ký lúc \(acc.createdAt.formatted(date: .abbreviated, time: .shortened))")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                                Text("CHỜ DUYỆT")
                                    .font(.caption2.bold())
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 3)
                                    .background(Color.orange.opacity(0.25))
                                    .foregroundColor(.orange)
                                    .cornerRadius(4)
                            }
                            HStack(spacing: 10) {
                                Button {
                                    store.approveAccount(acc.id)
                                } label: {
                                    Label("Duyệt", systemImage: "checkmark.circle.fill")
                                        .font(.subheadline.bold())
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 8)
                                        .background(Color.green.opacity(0.25))
                                        .foregroundColor(.green)
                                        .cornerRadius(6)
                                }
                                .buttonStyle(.borderless)

                                Button {
                                    store.rejectAccount(acc.id)
                                } label: {
                                    Label("Từ chối", systemImage: "xmark.circle.fill")
                                        .font(.subheadline.bold())
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 8)
                                        .background(Color.sbRed.opacity(0.25))
                                        .foregroundColor(.sbRed)
                                        .cornerRadius(6)
                                }
                                .buttonStyle(.borderless)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .listRowBackground(Color.sbSurface)

            Section("Tài khoản đã duyệt (\(store.approvedAccounts.count))") {
                ForEach(store.approvedAccounts) { acc in
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(spacing: 6) {
                                Text(acc.username)
                                    .font(.headline)
                                if acc.id == store.currentUserId {
                                    Text("(Bạn)")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                            Text(acc.role.displayName.uppercased())
                                .font(.caption2.bold())
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background((acc.role == .admin ? Color.sbRed : Color.gray).opacity(0.25))
                                .foregroundColor(acc.role == .admin ? .sbRed : .white)
                                .cornerRadius(4)
                        }
                        Spacer()
                        if acc.id != store.currentUserId {
                            Menu {
                                if acc.role == .user {
                                    Button {
                                        handleResult(store.setRole(acc.id, role: .admin))
                                    } label: {
                                        Label("Cấp quyền Admin", systemImage: "shield.fill")
                                    }
                                } else {
                                    Button {
                                        handleResult(store.setRole(acc.id, role: .user))
                                    } label: {
                                        Label("Hạ về Thành viên", systemImage: "person.fill")
                                    }
                                }
                                Button(role: .destructive) {
                                    handleResult(store.deleteAccount(acc.id))
                                } label: {
                                    Label("Xóa tài khoản", systemImage: "trash")
                                }
                            } label: {
                                Image(systemName: "ellipsis.circle")
                                    .font(.title3)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
            .listRowBackground(Color.sbSurface)

            if !store.rejectedAccounts.isEmpty {
                Section("Đã từ chối (\(store.rejectedAccounts.count))") {
                    ForEach(store.rejectedAccounts) { acc in
                        HStack {
                            Text(acc.username).font(.subheadline)
                            Spacer()
                            Button("Duyệt lại") {
                                store.approveAccount(acc.id)
                            }
                            .font(.caption.bold())
                            .foregroundColor(.green)
                            .buttonStyle(.borderless)

                            Button("Xóa") {
                                handleResult(store.deleteAccount(acc.id))
                            }
                            .font(.caption.bold())
                            .foregroundColor(.sbRed)
                            .buttonStyle(.borderless)
                            .padding(.leading, 8)
                        }
                    }
                }
                .listRowBackground(Color.sbSurface)
            }
        }
        .scrollContentBackground(.hidden)
    }

    private func handleResult(_ result: Result<Void, StoreError>) {
        if case .failure(let err) = result {
            accountErrorMessage = err.localizedDescription
        }
    }
}

struct CreateAdminSheet: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    @State private var username = ""
    @State private var password = ""
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("Thông tin tài khoản Admin mới") {
                    TextField("Tên đăng nhập (username)", text: $username)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    SecureField("Mật khẩu (tối thiểu 4 ký tự)", text: $password)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }
                Section {
                    Text("Tài khoản tạo ở đây sẽ có ngay quyền Admin (duyệt tài khoản, tạo Admin khác, đăng/sửa/xóa phim và tập phim).")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                if let err = errorMessage {
                    Section {
                        Text(err).foregroundColor(.sbRed)
                    }
                }
            }
            .navigationTitle("Tạo tài khoản Admin")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Hủy") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Tạo") {
                        switch store.createAdminAccount(username: username, password: password) {
                        case .success:
                            dismiss()
                        case .failure(let err):
                            errorMessage = err.localizedDescription
                        }
                    }
                }
            }
        }
    }
}
