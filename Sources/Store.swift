import SwiftUI
import CryptoKit
import UIKit

struct AppDatabase: Codable {
    var accounts: [UserAccount]
    var movies: [Movie]
    var currentUserId: UUID?
    var language: AppLanguage
    var appIcon: AppIconOption
}

enum StoreError: LocalizedError {
    case message(String)

    var errorDescription: String? {
        switch self {
        case .message(let text): return text
        }
    }
}

/// Quản lý toàn bộ trạng thái ứng dụng LyCute: ngôn ngữ, 5 logo app, tài khoản & duyệt Admin, phim & tập phim, lưu JSON cục bộ.
final class Store: ObservableObject {
    @Published private(set) var accounts: [UserAccount] = []
    @Published private(set) var movies: [Movie] = []
    @Published private(set) var currentUserId: UUID?
    @Published private(set) var language: AppLanguage = .vi
    @Published private(set) var appIcon: AppIconOption = .classic
    @Published var isSyncingAPI: Bool = false
    @Published var apiStatusMessage: String?

    private let dbURL: URL
    private let passwordSalt = "LyCute.v3.Salt"
    private let defaultAdminPasswordHash = "6adee5e1438f7dd04d3a5f68fb5cb48dbc519c6c010cfc9a625426dc25a1c4ca"

    var l10n: L10n { L10n(lang: language) }

    init() {
        let baseDir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let appDir = baseDir.appendingPathComponent("LyCute", isDirectory: true)
        try? FileManager.default.createDirectory(at: appDir, withIntermediateDirectories: true)
        self.dbURL = appDir.appendingPathComponent("lycute_db.json")

        load()
        ensureBootstrapData()
        Task { [weak self] in
            await self?.autoSyncAppleMoviesIfNeeded()
        }
    }

    // MARK: - Ngôn ngữ & Biểu tượng ứng dụng (5 logo)

    func setLanguage(_ newLanguage: AppLanguage) {
        language = newLanguage
        save()
    }

    func setAppIcon(_ option: AppIconOption, completion: ((String?) -> Void)? = nil) {
        appIcon = option
        save()

        guard UIApplication.shared.supportsAlternateIcons else {
            completion?(nil)
            return
        }
        UIApplication.shared.setAlternateIconName(option.alternateIconName) { error in
            DispatchQueue.main.async {
                completion?(error?.localizedDescription)
            }
        }
    }

    // MARK: - Người dùng hiện tại

    var currentUser: UserAccount? {
        guard let id = currentUserId else { return nil }
        return accounts.first { $0.id == id && $0.status == .approved }
    }

    private var currentUserIndex: Int? {
        guard let id = currentUserId else { return nil }
        return accounts.firstIndex { $0.id == id }
    }

    var isAdmin: Bool {
        currentUser?.role == .admin
    }

    var pendingAccounts: [UserAccount] {
        accounts.filter { $0.status == .pending }.sorted { $0.createdAt > $1.createdAt }
    }

    var approvedAccounts: [UserAccount] {
        accounts.filter { $0.status == .approved }.sorted {
            if $0.role != $1.role { return $0.role == .admin }
            return $0.username.localizedCaseInsensitiveCompare($1.username) == .orderedAscending
        }
    }

    var rejectedAccounts: [UserAccount] {
        accounts.filter { $0.status == .rejected }.sorted { $0.createdAt > $1.createdAt }
    }

    // MARK: - Cập nhật hồ sơ người dùng

    func updateCurrentProfile(
        displayName: String,
        avatar: AvatarPreset,
        autoplayNext: Bool,
        autoplayPreviews: Bool,
        preferredAudioSubtitle: String,
        profilePIN: String
    ) {
        guard let idx = currentUserIndex else { return }
        let trimmed = displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        accounts[idx].displayName = trimmed.isEmpty ? accounts[idx].username : trimmed
        accounts[idx].avatar = avatar
        accounts[idx].autoplayNextEpisode = autoplayNext
        accounts[idx].autoplayPreviews = autoplayPreviews
        accounts[idx].preferredAudioSubtitle = preferredAudioSubtitle
        accounts[idx].profilePIN = profilePIN
        save()
    }

    // MARK: - Đăng nhập / Đăng ký / Đăng xuất

    func register(username: String, password: String) -> Result<String, StoreError> {
        let cleanUser = username.trimmingCharacters(in: .whitespacesAndNewlines)
        guard cleanUser.count >= 3 else {
            return .failure(.message(language == .vi
                ? "Tên đăng nhập phải có ít nhất 3 ký tự."
                : "Username must be at least 3 characters."))
        }
        guard !cleanUser.contains(where: { $0.isWhitespace }) else {
            return .failure(.message(language == .vi
                ? "Tên đăng nhập không được chứa khoảng trắng."
                : "Username cannot contain spaces."))
        }
        guard password.count >= 4 else {
            return .failure(.message(language == .vi
                ? "Mật khẩu phải có ít nhất 4 ký tự."
                : "Password must be at least 4 characters."))
        }
        if accounts.contains(where: { $0.username.lowercased() == cleanUser.lowercased() }) {
            return .failure(.message(language == .vi
                ? "Tên đăng nhập '\(cleanUser)' đã tồn tại."
                : "Username '\(cleanUser)' already exists."))
        }

        let newAccount = UserAccount(
            username: cleanUser,
            displayName: cleanUser,
            passwordHash: hashPassword(password),
            role: .user,
            status: .pending,
            avatar: .midnight
        )
        accounts.append(newAccount)
        save()
        return .success(language == .vi
            ? "Đã gửi yêu cầu tạo tài khoản '\(cleanUser)'. Vui lòng chờ Admin duyệt trước khi đăng nhập."
            : "Account request for '\(cleanUser)' sent. Please wait for Admin approval before signing in.")
    }

    func login(username: String, password: String) -> Result<UserAccount, StoreError> {
        let cleanUser = username.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanUser.isEmpty, !password.isEmpty else {
            return .failure(.message(language == .vi
                ? "Vui lòng nhập đầy đủ tên đăng nhập và mật khẩu."
                : "Please enter both username and password."))
        }
        guard let account = accounts.first(where: { $0.username.lowercased() == cleanUser.lowercased() }) else {
            return .failure(.message(language == .vi ? "Tài khoản không tồn tại." : "Account does not exist."))
        }
        guard account.passwordHash == hashPassword(password) else {
            return .failure(.message(language == .vi ? "Mật khẩu không chính xác." : "Incorrect password."))
        }

        switch account.status {
        case .pending:
            return .failure(.message(language == .vi
                ? "Tài khoản '\(account.username)' đang chờ Admin duyệt."
                : "Account '\(account.username)' is still pending Admin approval."))
        case .rejected:
            return .failure(.message(language == .vi
                ? "Tài khoản '\(account.username)' đã bị Admin từ chối."
                : "Account '\(account.username)' was rejected by Admin."))
        case .approved:
            currentUserId = account.id
            save()
            return .success(account)
        }
    }

    func logout() {
        currentUserId = nil
        save()
    }

    func changeOwnPassword(oldPassword: String, newPassword: String) -> Result<Void, StoreError> {
        guard let idx = currentUserIndex else {
            return .failure(.message(language == .vi ? "Bạn chưa đăng nhập." : "Not signed in."))
        }
        guard accounts[idx].passwordHash == hashPassword(oldPassword) else {
            return .failure(.message(language == .vi ? "Mật khẩu hiện tại không đúng." : "Current password is incorrect."))
        }
        guard newPassword.count >= 4 else {
            return .failure(.message(language == .vi ? "Mật khẩu mới phải có ít nhất 4 ký tự." : "New password must be at least 4 characters."))
        }
        accounts[idx].passwordHash = hashPassword(newPassword)
        save()
        return .success(())
    }

    // MARK: - Admin: Tài khoản

    func approveAccount(_ id: UUID) {
        guard isAdmin, let idx = accounts.firstIndex(where: { $0.id == id }) else { return }
        accounts[idx].status = .approved
        save()
    }

    func rejectAccount(_ id: UUID) {
        guard isAdmin, id != currentUserId, let idx = accounts.firstIndex(where: { $0.id == id }) else { return }
        accounts[idx].status = .rejected
        save()
    }

    func createAdminAccount(username: String, password: String) -> Result<UserAccount, StoreError> {
        guard isAdmin else {
            return .failure(.message(language == .vi ? "Bạn không có quyền Admin." : "Admin access required."))
        }
        let cleanUser = username.trimmingCharacters(in: .whitespacesAndNewlines)
        guard cleanUser.count >= 3 else {
            return .failure(.message(language == .vi ? "Tên đăng nhập phải có ít nhất 3 ký tự." : "Username must be at least 3 characters."))
        }
        guard !cleanUser.contains(where: { $0.isWhitespace }) else {
            return .failure(.message(language == .vi ? "Tên đăng nhập không được chứa khoảng trắng." : "Username cannot contain spaces."))
        }
        guard password.count >= 4 else {
            return .failure(.message(language == .vi ? "Mật khẩu phải có ít nhất 4 ký tự." : "Password must be at least 4 characters."))
        }
        if accounts.contains(where: { $0.username.lowercased() == cleanUser.lowercased() }) {
            return .failure(.message(language == .vi ? "Tên đăng nhập '\(cleanUser)' đã tồn tại." : "Username '\(cleanUser)' already exists."))
        }

        let admin = UserAccount(
            username: cleanUser,
            displayName: cleanUser,
            passwordHash: hashPassword(password),
            role: .admin,
            status: .approved,
            avatar: .crimson
        )
        accounts.append(admin)
        save()
        return .success(admin)
    }

    func setRole(_ id: UUID, role: UserRole) -> Result<Void, StoreError> {
        guard isAdmin else { return .failure(.message("Admin required.")) }
        guard let idx = accounts.firstIndex(where: { $0.id == id }) else {
            return .failure(.message(language == .vi ? "Không tìm thấy tài khoản." : "Account not found."))
        }
        if id == currentUserId && role != .admin {
            return .failure(.message(language == .vi ? "Không thể tự hạ quyền Admin của chính mình." : "Cannot demote yourself."))
        }
        if accounts[idx].role == .admin && role != .admin {
            let adminCount = accounts.filter { $0.role == .admin && $0.status == .approved }.count
            if adminCount <= 1 {
                return .failure(.message(language == .vi ? "Hệ thống phải có ít nhất 1 Admin." : "At least one Admin is required."))
            }
        }
        accounts[idx].role = role
        save()
        return .success(())
    }

    func deleteAccount(_ id: UUID) -> Result<Void, StoreError> {
        guard isAdmin else { return .failure(.message("Admin required.")) }
        guard id != currentUserId else {
            return .failure(.message(language == .vi ? "Không thể xóa tài khoản đang đăng nhập." : "Cannot delete active account."))
        }
        guard let idx = accounts.firstIndex(where: { $0.id == id }) else {
            return .failure(.message(language == .vi ? "Không tìm thấy tài khoản." : "Account not found."))
        }
        if accounts[idx].role == .admin && accounts[idx].status == .approved {
            let adminCount = accounts.filter { $0.role == .admin && $0.status == .approved }.count
            if adminCount <= 1 {
                return .failure(.message(language == .vi ? "Không thể xóa tài khoản Admin cuối cùng." : "Cannot delete the last Admin."))
            }
        }
        accounts.remove(at: idx)
        save()
        return .success(())
    }

    // MARK: - Admin: Quản lý phim & tập phim

    func movie(by id: UUID) -> Movie? {
        movies.first { $0.id == id }
    }

    func addMovie(_ movie: Movie) {
        guard isAdmin else { return }
        var item = movie
        item.episodes = item.sortedEpisodes
        movies.insert(item, at: 0)
        save()
    }

    /// Nhập hàng loạt phim từ API (bỏ qua phim trùng tên) và trả về số phim mới thêm.
    @MainActor
    @discardableResult
    func mergeImportedMovies(_ imported: [Movie], prepend: Bool = true) -> Int {
        var existingTitles = Set(movies.map { $0.title.lowercased() })
        var addedCount = 0
        let ordered = prepend ? imported.reversed() : imported
        for item in ordered {
            let key = item.title.lowercased()
            guard !existingTitles.contains(key) else { continue }
            existingTitles.insert(key)
            if prepend {
                movies.insert(item, at: 0)
            } else {
                movies.append(item)
            }
            addedCount += 1
        }
        if addedCount > 0 { save() }
        return addedCount
    }

    /// Tự động xóa phim mẫu không có video thật, nạp 15 Phim Việt YouTube chính chủ + 10 thể loại Apple Movies VN.
    @MainActor
    func autoSyncAppleMoviesIfNeeded() async {
        let fakeHosts = ["test-streams.mux.dev", "commondatastorage.googleapis.com"]
        let before = movies.count
        movies.removeAll { movie in
            if movie.youtubeTrailerID != nil { return false }
            let isFakeSingle = movie.type == .single && movie.localVideoFilename.isEmpty
                && (movie.videoURLString.isEmpty || fakeHosts.contains(where: { movie.videoURLString.contains($0) }))
            let isFakeSeries = movie.type == .series
                && movie.episodes.allSatisfy { ep in
                    ep.localVideoFilename.isEmpty && (ep.videoURLString.isEmpty || fakeHosts.contains(where: { ep.videoURLString.contains($0) }))
                }
            return isFakeSingle || isFakeSeries
        }
        if movies.count != before { save() }

        let hasOfficialVN = movies.contains { $0.tags.contains("Phim Việt") && $0.youtubeTrailerID != nil }
        if !hasOfficialVN {
            let _ = mergeImportedMovies(MovieAPIService.vietnameseOfficialYouTubeCatalog(), prepend: true)
        }

        let remoteCount = movies.filter { $0.posterURLString.contains("mzstatic.com") }.count
        guard remoteCount < 20 else { return }
        await syncAppleTopMovies(country: "vn", silent: true)
    }

    @MainActor
    func syncAppleTopMovies(country: String = "vn", silent: Bool = false) async {
        isSyncingAPI = true
        if !silent { apiStatusMessage = nil }
        defer { isSyncingAPI = false }
        do {
            let fetched = try await MovieAPIService.fetchAppleMoviesAllGenres(country: country, perGenreLimit: 12)
            let count = mergeImportedMovies(fetched, prepend: true)
            if !silent {
                apiStatusMessage = language == .vi
                    ? "Đã đồng bộ \(count) phim đa thể loại (10 thể loại) từ Apple Movies \(country.uppercased())."
                    : "Synced \(count) movies across 10 genres from Apple Movies \(country.uppercased())."
            }
        } catch {
            if !silent {
                apiStatusMessage = error.localizedDescription
            }
        }
    }

    @MainActor
    func importTVMazeSeries(_ show: OnlineSeriesResult) async -> Result<Movie, StoreError> {
        isSyncingAPI = true
        defer { isSyncingAPI = false }
        do {
            let movie = try await MovieAPIService.fetchTVMazeSeriesAsMovie(show: show)
            let _ = mergeImportedMovies([movie], prepend: true)
            return .success(movie)
        } catch {
            return .failure(.message(error.localizedDescription))
        }
    }

    @MainActor
    func importCustomAPI(urlString: String) async -> Result<Int, StoreError> {
        isSyncingAPI = true
        defer { isSyncingAPI = false }
        do {
            let fetched = try await MovieAPIService.importFromCustomURL(urlString)
            let count = mergeImportedMovies(fetched, prepend: true)
            return .success(count)
        } catch {
            return .failure(.message(error.localizedDescription))
        }
    }

    func updateMovie(_ movie: Movie) {
        guard isAdmin, let idx = movies.firstIndex(where: { $0.id == movie.id }) else { return }
        var item = movie
        item.episodes = item.sortedEpisodes
        movies[idx] = item
        save()
    }

    func deleteMovie(_ id: UUID) {
        guard isAdmin else { return }
        if let existing = movies.first(where: { $0.id == id }) {
            LocalImageStore.deleteImage(filename: existing.localBannerFilename)
            LocalImageStore.deleteImage(filename: existing.localPosterFilename)
            LocalVideoStore.deleteVideo(filename: existing.localVideoFilename)
            for ep in existing.episodes {
                LocalVideoStore.deleteVideo(filename: ep.localVideoFilename)
            }
        }
        movies.removeAll { $0.id == id }
        for i in accounts.indices {
            accounts[i].myList.removeAll { $0 == id }
            accounts[i].downloadedIds.removeAll { $0 == id }
            accounts[i].watchedTrailers.removeAll { $0 == id }
        }
        save()
    }

    func trailerRequest(for movie: Movie) -> TrailerPlaybackRequest? {
        guard movie.hasTrailer else { return nil }
        return TrailerPlaybackRequest(
            movieId: movie.id,
            movieTitle: movie.title,
            trailerURLString: movie.trailerURLString.trimmingCharacters(in: .whitespacesAndNewlines)
        )
    }

    // MARK: - Tương tác người dùng (Danh sách, Tải xuống, Xếp hạng, Tiếp tục xem)

    var myListMovies: [Movie] {
        guard let user = currentUser else { return [] }
        return user.myList.compactMap { id in movies.first { $0.id == id } }
    }

    var downloadedMovies: [Movie] {
        guard let user = currentUser else { return [] }
        return user.downloadedIds.compactMap { id in movies.first { $0.id == id } }
    }

    var continueWatchingMovies: [Movie] {
        movies.filter { hasStarted($0) }
    }

    var watchedTrailerMovies: [Movie] {
        guard let user = currentUser else { return [] }
        let list = user.watchedTrailers.compactMap { id in movies.first { $0.id == id } }
        return list.isEmpty ? Array(movies.suffix(4)) : list
    }

    func isInList(_ movie: Movie) -> Bool {
        currentUser?.myList.contains(movie.id) ?? false
    }

    func toggleList(_ movie: Movie) {
        guard let idx = currentUserIndex else { return }
        if let pos = accounts[idx].myList.firstIndex(of: movie.id) {
            accounts[idx].myList.remove(at: pos)
        } else {
            accounts[idx].myList.insert(movie.id, at: 0)
        }
        save()
    }

    func isDownloaded(_ movie: Movie) -> Bool {
        currentUser?.downloadedIds.contains(movie.id) ?? false
    }

    func toggleDownload(_ movie: Movie) {
        guard let idx = currentUserIndex else { return }
        if let pos = accounts[idx].downloadedIds.firstIndex(of: movie.id) {
            accounts[idx].downloadedIds.remove(at: pos)
        } else {
            accounts[idx].downloadedIds.insert(movie.id, at: 0)
        }
        save()
    }

    func rating(for movie: Movie) -> UserRating? {
        currentUser?.ratings[movie.id]
    }

    func setRating(_ rating: UserRating?, for movie: Movie) {
        guard let idx = currentUserIndex else { return }
        if let rating {
            accounts[idx].ratings[movie.id] = rating
        } else {
            accounts[idx].ratings.removeValue(forKey: movie.id)
        }
        save()
    }

    func markTrailerWatched(_ movie: Movie) {
        guard let idx = currentUserIndex else { return }
        accounts[idx].watchedTrailers.removeAll { $0 == movie.id }
        accounts[idx].watchedTrailers.insert(movie.id, at: 0)
        save()
    }

    func progress(forKey key: String) -> Double {
        currentUser?.progress[key] ?? 0
    }

    func progress(for movie: Movie, episode: Episode? = nil) -> Double {
        let key = episode.map { "\(movie.id.uuidString):\($0.id.uuidString)" } ?? movie.id.uuidString
        return progress(forKey: key)
    }

    func progressFraction(for movie: Movie, episode: Episode? = nil) -> Double {
        let sec = progress(for: movie, episode: episode)
        let totalMin = episode?.durationMinutes ?? movie.durationMinutes
        let totalSec = Double(max(1, totalMin * 60))
        return min(1.0, max(0.0, sec / totalSec))
    }

    func setProgress(forKey key: String, seconds: Double) {
        guard let idx = currentUserIndex, seconds.isFinite else { return }
        accounts[idx].progress[key] = max(0, seconds)
        save()
    }

    func removeFromContinueWatching(_ movie: Movie) {
        guard let idx = currentUserIndex else { return }
        let prefix = movie.id.uuidString
        accounts[idx].progress = accounts[idx].progress.filter { !$0.key.hasPrefix(prefix) }
        save()
    }

    func hasStarted(_ movie: Movie) -> Bool {
        guard let prog = currentUser?.progress else { return false }
        if (prog[movie.id.uuidString] ?? 0) > 1 { return true }
        return movie.episodes.contains { (prog["\(movie.id.uuidString):\($0.id.uuidString)"] ?? 0) > 1 }
    }

    func resumeRequest(for movie: Movie) -> PlaybackRequest? {
        switch movie.type {
        case .single:
            guard let url = movie.singleVideoURL else { return nil }
            return PlaybackRequest(
                movieId: movie.id,
                movieTitle: movie.title,
                episode: nil,
                streamURL: url,
                totalDurationMinutes: movie.durationMinutes
            )
        case .series:
            let eps = movie.sortedEpisodes
            if let started = eps.last(where: { progress(for: movie, episode: $0) > 1 }), let url = started.videoURL {
                return PlaybackRequest(
                    movieId: movie.id,
                    movieTitle: movie.title,
                    episode: started,
                    streamURL: url,
                    totalDurationMinutes: started.durationMinutes
                )
            }
            if let first = eps.first(where: { $0.videoURL != nil }), let url = first.videoURL {
                return PlaybackRequest(
                    movieId: movie.id,
                    movieTitle: movie.title,
                    episode: first,
                    streamURL: url,
                    totalDurationMinutes: first.durationMinutes
                )
            }
            return nil
        }
    }

    func nextEpisodeRequest(after request: PlaybackRequest) -> PlaybackRequest? {
        guard let currentEp = request.episode,
              let movie = movie(by: request.movieId) else { return nil }
        let eps = movie.sortedEpisodes
        guard let idx = eps.firstIndex(where: { $0.id == currentEp.id }),
              idx + 1 < eps.count else { return nil }
        let next = eps[idx + 1]
        guard let url = next.videoURL else { return nil }
        return PlaybackRequest(
            movieId: movie.id,
            movieTitle: movie.title,
            episode: next,
            streamURL: url,
            totalDurationMinutes: next.durationMinutes
        )
    }

    // MARK: - Lưu & Tải JSON

    private func hashPassword(_ password: String) -> String {
        let digest = SHA256.hash(data: Data((passwordSalt + password).utf8))
        return digest.map { String(format: "%02x", $0) }.joined()
    }

    private func ensureBootstrapData() {
        var dirty = false
        if !accounts.contains(where: { $0.role == .admin && $0.status == .approved }) {
            let demoList = MockData.movies.prefix(3).map(\.id)
            var demoProgress: [String: Double] = [:]
            if let first = MockData.movies.first, let ep = first.sortedEpisodes.first {
                demoProgress["\(first.id.uuidString):\(ep.id.uuidString)"] = 720
            }
            if MockData.movies.count > 1, let ep = MockData.movies[1].sortedEpisodes.first {
                demoProgress["\(MockData.movies[1].id.uuidString):\(ep.id.uuidString)"] = 980
            }
            let defaultAdmin = UserAccount(
                username: "admin",
                displayName: "LyCute",
                passwordHash: defaultAdminPasswordHash,
                role: .admin,
                status: .approved,
                avatar: .noir,
                myList: Array(demoList),
                progress: demoProgress
            )
            accounts.insert(defaultAdmin, at: 0)
            dirty = true
        }
        if movies.isEmpty && !FileManager.default.fileExists(atPath: dbURL.path) {
            movies = MockData.movies
            dirty = true
        }
        if dirty { save() }
    }

    private func load() {
        guard let data = try? Data(contentsOf: dbURL) else { return }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        if let db = try? decoder.decode(AppDatabase.self, from: data) {
            self.accounts = db.accounts
            self.movies = db.movies
            self.currentUserId = db.currentUserId
            self.language = db.language
            self.appIcon = db.appIcon
        }
    }

    private func save() {
        let db = AppDatabase(
            accounts: accounts,
            movies: movies,
            currentUserId: currentUserId,
            language: language,
            appIcon: appIcon
        )
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted]
        if let data = try? encoder.encode(db) {
            try? data.write(to: dbURL, options: .atomic)
        }
    }
}
