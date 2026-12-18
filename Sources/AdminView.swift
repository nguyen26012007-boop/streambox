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
        VStack(spacing: 0) {
            Picker("", selection: $selectedTab) {
                Text("\(l10n.manageMovies) (\(store.movies.count))").tag(SectionTab.movies)
                Text(store.pendingAccounts.isEmpty
                     ? "\(l10n.manageAccounts) (\(store.accounts.count))"
                     : "\(l10n.manageAccounts) (\(store.pendingAccounts.count)!)").tag(SectionTab.accounts)
            }
            .pickerStyle(.segmented)
            .padding()

            if selectedTab == .movies {
                moviesManagementView(l10n)
            } else {
                accountsManagementView(l10n)
            }
        }
        .background(Color.lcBackground.ignoresSafeArea())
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
                                Text("\(String(movie.year)) • \(movie.infoSummary(l10n))")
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
