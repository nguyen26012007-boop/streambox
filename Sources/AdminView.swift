import SwiftUI

struct AdminView: View {
    enum SectionTab {
        case movies
        case accounts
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
    @State private var showAPIImport = false
    @State private var accountErrorMessage: String?

    private var filteredMovies: [Movie] {
        let q = movieSearch.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return store.movies }
        return store.movies.filter {
            $0.title.localizedCaseInsensitiveContains(q) || $0.genre.localizedCaseInsensitiveContains(q)
        }
    }

    var body: some View {
        let l10n = store.l10n
        ZStack {
            LiquidGlassBackdrop()
            VStack(spacing: 0) {
            // Thanh thống kê nhanh dễ nhìn cho Admin
            HStack(spacing: 10) {
                adminStatPill(
                    value: "\(store.movies.count)",
                    label: l10n.manageMovies,
                    color: .white
                )
                adminStatPill(
                    value: "\(store.movies.filter { $0.type == .series }.count)",
                    label: "Series",
                    color: .purple
                )
                adminStatPill(
                    value: "\(store.pendingAccounts.count)",
                    label: l10n.pendingApproval,
                    color: store.pendingAccounts.isEmpty ? .green : .orange
                )
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)

            Picker("", selection: $selectedTab) {
                Text("\(l10n.manageMovies) (\(store.movies.count))").tag(SectionTab.movies)
                Text(store.pendingAccounts.isEmpty
                     ? "\(l10n.manageAccounts) (\(store.accounts.count))"
                     : "\(l10n.manageAccounts) (\(store.pendingAccounts.count)!)").tag(SectionTab.accounts)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)

            if selectedTab == .movies {
                moviesManagementView(l10n)
            } else {
                accountsManagementView(l10n)
            }
        }
        }
        .navigationTitle(l10n.adminPanel)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                if selectedTab == .movies {
                    Button {
                        movieSheet = MovieSheetItem(movie: nil)
                    } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                    .tint(.lcRed)
                } else {
                    Button {
                        showCreateAdmin = true
                    } label: {
                        Image(systemName: "person.badge.plus")
                    }
                    .tint(.lcRed)
                }
            }
        }
        .sheet(item: $movieSheet) { item in
            MovieEditorView(existingMovie: item.movie)
        }
        .sheet(isPresented: $showCreateAdmin) {
            CreateAdminSheet()
        }
        .sheet(isPresented: $showAPIImport) {
            MovieAPIImportSheet()
        }
        .alert(l10n.confirmDeleteMovie, isPresented: Binding(
            get: { movieToDelete != nil },
            set: { if !$0 { movieToDelete = nil } }
        )) {
            Button(l10n.cancel, role: .cancel) { movieToDelete = nil }
            Button(l10n.delete, role: .destructive) {
                if let m = movieToDelete {
                    store.deleteMovie(m.id)
                }
                movieToDelete = nil
            }
        } message: {
            Text(store.language == .vi
                 ? "Bạn có chắc muốn xóa '\(movieToDelete?.title ?? "")'?"
                 : "Are you sure you want to delete '\(movieToDelete?.title ?? "")'?")
        }
        .alert(l10n.notifications, isPresented: Binding(
            get: { accountErrorMessage != nil },
            set: { if !$0 { accountErrorMessage = nil } }
        )) {
            Button("OK", role: .cancel) { accountErrorMessage = nil }
        } message: {
            Text(accountErrorMessage ?? "")
        }
    }

    // MARK: - Quản lý phim

    private func moviesManagementView(_ l10n: L10n) -> some View {
        List {
            Section {
                Button {
                    movieSheet = MovieSheetItem(movie: nil)
                } label: {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(.lcRed)
                        Text(l10n.postNewMovie)
                            .font(.headline)
                            .foregroundColor(.white)
                    }
                }

                Button {
                    showAPIImport = true
                } label: {
                    HStack {
                        Image(systemName: "globe.asia.australia.fill")
                            .foregroundColor(.blue)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(store.language == .vi ? "Kho API Phim (Tự động tải phim)" : "Online Movie API Importer")
                                .font(.headline)
                                .foregroundColor(.white)
                            Text(store.language == .vi ? "Apple Movies VN • TVMaze Series • Link JSON/M3U" : "Apple Movies • TVMaze Series • Custom JSON/M3U")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
            .listRowBackground(Color.lcSurface)

            Section {
                HStack {
                    Image(systemName: "magnifyingglass").foregroundColor(.secondary)
                    TextField(l10n.filterMoviesPlaceholder, text: $movieSearch)
                }
            }
            .listRowBackground(Color.lcSurface)

            Section("\(l10n.manageMovies) (\(filteredMovies.count))") {
                ForEach(filteredMovies) { movie in
                    HStack(spacing: 12) {
                        PosterView(movie: movie, width: 52, heightRatio: 1.45, showBadges: false)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(movie.title)
                                .font(.headline)
                                .lineLimit(1)
                            HStack(spacing: 6) {
                                Text(movie.type == .series ? l10n.seriesBadge : l10n.singleBadge)
                                    .font(.caption2.bold())
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background((movie.type == .series ? Color.purple : Color.blue).opacity(0.3))
                                    .foregroundColor(movie.type == .series ? .purple : .cyan)
                                    .cornerRadius(4)
                                if movie.hasLocalVideo {
                                    Text(store.language == .vi ? "TỪ MÁY" : "LOCAL")
                                        .font(.caption2.bold())
                                        .padding(.horizontal, 5)
                                        .padding(.vertical, 2)
                                        .background(Color.green.opacity(0.25))
                                        .foregroundColor(.green)
                                        .cornerRadius(4)
                                }
                                if movie.youtubeTrailerID != nil {
                                    Text("YT")
                                        .font(.caption2.bold())
                                        .padding(.horizontal, 5)
                                        .padding(.vertical, 2)
                                        .background(Color.lcRed.opacity(0.25))
                                        .foregroundColor(.lcRed)
                                        .cornerRadius(4)
                                }
                            }
                            Text("\(String(movie.year)) • \(movie.infoSummary(l10n)) • \(movie.genre)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .lineLimit(1)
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
                                .foregroundColor(.lcRed)
                        }
                        .buttonStyle(.borderless)
                    }
                    .padding(.vertical, 3)
                }
            }
            .listRowBackground(Color.lcSurface)
        }
        .scrollContentBackground(.hidden)
    }

    // MARK: - Quản lý tài khoản

    private func accountsManagementView(_ l10n: L10n) -> some View {
        List {
            Section {
                Button {
                    showCreateAdmin = true
                } label: {
                    HStack {
                        Image(systemName: "person.badge.shield.checkmark.fill")
                            .foregroundColor(.lcRed)
                        Text(l10n.createAdminBtn)
                            .font(.headline)
                            .foregroundColor(.white)
                    }
                }
            }
            .listRowBackground(Color.lcSurface)

            Section("\(l10n.pendingApproval) (\(store.pendingAccounts.count))") {
                if store.pendingAccounts.isEmpty {
                    Text(l10n.noPendingRequests)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                } else {
                    ForEach(store.pendingAccounts) { acc in
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(acc.username).font(.headline)
                                    Text(acc.createdAt.formatted(date: .abbreviated, time: .shortened))
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                                Text(store.language == .vi ? "CHỜ DUYỆT" : "PENDING")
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
                                    Label(l10n.approve, systemImage: "checkmark.circle.fill")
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
                                    Label(l10n.reject, systemImage: "xmark.circle.fill")
                                        .font(.subheadline.bold())
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 8)
                                        .background(Color.lcRed.opacity(0.25))
                                        .foregroundColor(.lcRed)
                                        .cornerRadius(6)
                                }
                                .buttonStyle(.borderless)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .listRowBackground(Color.lcSurface)

            Section("\(l10n.approvedAccounts) (\(store.approvedAccounts.count))") {
                ForEach(store.approvedAccounts) { acc in
                    HStack {
                        ProfileAvatarView(preset: acc.avatar, size: 34, cornerRadius: 8)
                        VStack(alignment: .leading, spacing: 3) {
                            HStack(spacing: 6) {
                                Text(acc.username).font(.headline)
                                if acc.id == store.currentUserId {
                                    Text(store.language == .vi ? "(Bạn)" : "(You)")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                            Text(acc.role.label(store.language).uppercased())
                                .font(.caption2.bold())
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background((acc.role == .admin ? Color.lcRed : Color.gray).opacity(0.25))
                                .foregroundColor(acc.role == .admin ? .lcRed : .white)
                                .cornerRadius(4)
                        }
                        Spacer()
                        if acc.id != store.currentUserId {
                            Menu {
                                if acc.role == .user {
                                    Button {
                                        handleResult(store.setRole(acc.id, role: .admin))
                                    } label: {
                                        Label(l10n.promoteToAdmin, systemImage: "shield.fill")
                                    }
                                } else {
                                    Button {
                                        handleResult(store.setRole(acc.id, role: .user))
                                    } label: {
                                        Label(l10n.demoteToMember, systemImage: "person.fill")
                                    }
                                }
                                Button(role: .destructive) {
                                    handleResult(store.deleteAccount(acc.id))
                                } label: {
                                    Label(l10n.deleteAccount, systemImage: "trash")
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
            .listRowBackground(Color.lcSurface)

            if !store.rejectedAccounts.isEmpty {
                Section("\(l10n.rejectedAccounts) (\(store.rejectedAccounts.count))") {
                    ForEach(store.rejectedAccounts) { acc in
                        HStack {
                            Text(acc.username).font(.subheadline)
                            Spacer()
                            Button(l10n.approveAgain) {
                                store.approveAccount(acc.id)
                            }
                            .font(.caption.bold())
                            .foregroundColor(.green)
                            .buttonStyle(.borderless)

                            Button(l10n.delete) {
                                handleResult(store.deleteAccount(acc.id))
                            }
                            .font(.caption.bold())
                            .foregroundColor(.lcRed)
                            .buttonStyle(.borderless)
                            .padding(.leading, 8)
                        }
                    }
                }
                .listRowBackground(Color.lcSurface)
            }
        }
        .scrollContentBackground(.hidden)
    }

    private func adminStatPill(value: String, label: String, color: Color) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.headline.bold())
                .foregroundColor(color)
            Text(label)
                .font(.caption2)
                .foregroundColor(.secondary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 11)
        .liquidGlassCard(cornerRadius: 16, tint: .white, tintOpacity: 0.13, darkBackdrop: 0.04, shadowRadius: 8)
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
        let l10n = store.l10n
        NavigationStack {
            Form {
                Section(l10n.createAdminTitle) {
                    TextField(l10n.usernamePlaceholder, text: $username)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    SecureField(l10n.passwordPlaceholder, text: $password)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }
                if let err = errorMessage {
                    Section {
                        Text(err).foregroundColor(.lcRed)
                    }
                }
            }
            .navigationTitle(l10n.createAdminTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(l10n.cancel) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(l10n.create) {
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

// MARK: - Kho API Phim (Apple Movies VN + TVMaze Series + Custom JSON/M3U)

struct MovieAPIImportSheet: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss

    @State private var searchQuery = ""
    @State private var tvResults: [OnlineSeriesResult] = []
    @State private var isSearching = false
    @State private var customURL = ""
    @State private var statusBanner: String?
    @State private var isError = false
    @State private var importingID: Int?

    var body: some View {
        let isVi = store.language == .vi
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if let msg = statusBanner {
                        HStack(spacing: 8) {
                            Image(systemName: isError ? "exclamationmark.triangle.fill" : "checkmark.circle.fill")
                                .foregroundColor(isError ? .lcRed : .green)
                            Text(msg)
                                .font(.lcMedium(13))
                                .foregroundColor(.white)
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background((isError ? Color.lcRed : Color.green).opacity(0.2))
                        .cornerRadius(8)
                    }

                    // 1. Apple Movies Vietnam Top Chart (1 chạm đồng bộ phim thật + poster HD + video .m4v)
                    VStack(alignment: .leading, spacing: 10) {
                        Label(isVi ? "Top Phim Rạp (Apple Movies API)" : "Top Theatrical Movies (Apple API)", systemImage: "film.stack")
                            .font(.lcBold(15))
                            .foregroundColor(.white)
                        Text(isVi
                             ? "Tự động tải danh sách phim mới kèm ảnh poster HD và link phát trực tiếp (không cần API key)."
                             : "Auto-sync trending theatrical movies with HD posters and playable video streams (no API key needed).")
                            .font(.lcRegular(12.5))
                            .foregroundColor(Color.lcMuted)

                        HStack(spacing: 8) {
                            Button {
                                Task {
                                    isError = false
                                    await store.syncAppleTopMovies(country: "vn", silent: false)
                                    statusBanner = store.apiStatusMessage
                                }
                            } label: {
                                HStack(spacing: 6) {
                                    if store.isSyncingAPI {
                                        ProgressView().tint(.white).scaleEffect(0.8)
                                    } else {
                                        Image(systemName: "arrow.down.circle.fill")
                                    }
                                    Text(isVi ? "Đồng bộ Top VN" : "Sync Top VN")
                                        .font(.lcBold(13.5))
                                }
                                .frame(maxWidth: .infinity)
                                .frame(height: 42)
                                .background(Color.lcRed)
                                .foregroundColor(.white)
                                .cornerRadius(6)
                            }
                            .buttonStyle(.plain)
                            .disabled(store.isSyncingAPI)

                            Button {
                                Task {
                                    isError = false
                                    await store.syncAppleTopMovies(country: "us", silent: false)
                                    statusBanner = store.apiStatusMessage
                                }
                            } label: {
                                Text(isVi ? "Top US" : "Top US")
                                    .font(.lcBold(13.5))
                                    .frame(width: 96, height: 42)
                                    .background(Color(hex: "2B2B2B"))
                                    .foregroundColor(.white)
                                    .cornerRadius(6)
                            }
                            .buttonStyle(.plain)
                            .disabled(store.isSyncingAPI)
                        }
                    }
                    .padding(14)
                    .background(Color(hex: "1A1A1A"))
                    .cornerRadius(10)

                    // 2. Tìm & Nhập Phim Bộ từ TVMaze API (tự lấy đủ Season + Tập + Ảnh 16:9)
                    VStack(alignment: .leading, spacing: 10) {
                        Label(isVi ? "Tìm Phim Bộ trực tuyến (TVMaze API)" : "Search TV Series (TVMaze API)", systemImage: "tv")
                            .font(.lcBold(15))
                            .foregroundColor(.white)

                        HStack(spacing: 8) {
                            TextField(isVi ? "VD: Squid Game, One Piece, Breaking Bad..." : "e.g. Squid Game, One Piece...", text: $searchQuery)
                                .font(.lcRegular(13.5))
                                .foregroundColor(.white)
                                .padding(.horizontal, 12)
                                .frame(height: 40)
                                .background(Color(hex: "2B2B2B"))
                                .cornerRadius(6)
                                .onSubmit { runTVSearch() }

                            Button {
                                runTVSearch()
                            } label: {
                                Text(isVi ? "Tìm" : "Search")
                                    .font(.lcBold(13))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 14)
                                    .frame(height: 40)
                                    .background(Color.lcRed)
                                    .cornerRadius(6)
                            }
                            .buttonStyle(.plain)
                        }

                        if isSearching {
                            HStack(spacing: 8) {
                                ProgressView().tint(.lcRed)
                                Text(isVi ? "Đang tìm trên TVMaze..." : "Searching TVMaze...")
                                    .font(.lcRegular(12.5))
                                    .foregroundColor(Color.lcMuted)
                            }
                        }

                        ForEach(tvResults.prefix(8)) { show in
                            HStack(spacing: 12) {
                                AsyncImage(url: URL(string: show.posterURL)) { phase in
                                    if case .success(let img) = phase {
                                        img.resizable().scaledToFill()
                                    } else {
                                        Color(hex: "262626")
                                    }
                                }
                                .frame(width: 48, height: 68)
                                .clipShape(RoundedRectangle(cornerRadius: 4))

                                VStack(alignment: .leading, spacing: 3) {
                                    Text(show.title)
                                        .font(.lcSemiBold(14))
                                        .foregroundColor(.white)
                                        .lineLimit(1)
                                    Text("\(String(show.year)) • \(show.genre) • \(show.ratingText)")
                                        .font(.lcRegular(11.5))
                                        .foregroundColor(Color.lcMuted)
                                }
                                Spacer()
                                Button {
                                    Task {
                                        importingID = show.id
                                        let res = await store.importTVMazeSeries(show)
                                        importingID = nil
                                        switch res {
                                        case .success(let added):
                                            isError = false
                                            statusBanner = isVi
                                                ? "Đã nhập '\(added.title)' (\(added.episodes.count) tập)!"
                                                : "Imported '\(added.title)' (\(added.episodes.count) episodes)!"
                                        case .failure(let err):
                                            isError = true
                                            statusBanner = err.localizedDescription
                                        }
                                    }
                                } label: {
                                    if importingID == show.id {
                                        ProgressView().tint(.white).scaleEffect(0.8)
                                    } else {
                                        Text(isVi ? "+ Nhập" : "+ Add")
                                            .font(.lcBold(12))
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 7)
                                            .background(Color.lcRed)
                                            .cornerRadius(5)
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(8)
                            .background(Color(hex: "121212"))
                            .cornerRadius(6)
                        }
                    }
                    .padding(14)
                    .background(Color(hex: "1A1A1A"))
                    .cornerRadius(10)

                    // 3. Nhập từ Link API JSON / M3U tùy chỉnh
                    VStack(alignment: .leading, spacing: 10) {
                        Label(isVi ? "Nhập từ Link API JSON / M3U tùy chỉnh" : "Custom JSON / M3U API URL", systemImage: "link.badge.plus")
                            .font(.lcBold(15))
                            .foregroundColor(.white)
                        TextField("https://.../movies.json hoặc playlist.m3u", text: $customURL)
                            .font(.lcRegular(13.5))
                            .foregroundColor(.white)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .keyboardType(.URL)
                            .padding(.horizontal, 12)
                            .frame(height: 42)
                            .background(Color(hex: "2B2B2B"))
                            .cornerRadius(6)

                        Button {
                            Task {
                                let res = await store.importCustomAPI(urlString: customURL)
                                switch res {
                                case .success(let count):
                                    isError = false
                                    statusBanner = isVi ? "Đã nhập \(count) phim từ API!" : "Imported \(count) titles!"
                                    customURL = ""
                                case .failure(let err):
                                    isError = true
                                    statusBanner = err.localizedDescription
                                }
                            }
                        } label: {
                            Text(isVi ? "Tải & Nhập từ link này" : "Fetch & Import")
                                .font(.lcBold(13.5))
                                .frame(maxWidth: .infinity)
                                .frame(height: 42)
                                .background(Color(hex: "333333"))
                                .foregroundColor(.white)
                                .cornerRadius(6)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(14)
                    .background(Color(hex: "1A1A1A"))
                    .cornerRadius(10)
                }
                .padding(16)
            }
            .background(Color.black.ignoresSafeArea())
            .navigationTitle(isVi ? "Kho API Phim" : "Movie API Hub")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(store.l10n.done) { dismiss() }
                        .foregroundColor(.white)
                }
            }
        }
    }

    private func runTVSearch() {
        let q = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return }
        isSearching = true
        Task {
            do {
                let list = try await MovieAPIService.searchTVMazeSeries(query: q)
                await MainActor.run {
                    tvResults = list
                    isSearching = false
                }
            } catch {
                await MainActor.run {
                    isError = true
                    statusBanner = error.localizedDescription
                    isSearching = false
                }
            }
        }
    }
}
