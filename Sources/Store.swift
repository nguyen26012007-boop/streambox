import SwiftUI
import CryptoKit

struct AppDatabase: Codable {
    var accounts: [UserAccount]
    var movies: [Movie]
    var currentUserId: UUID?
}

enum StoreError: LocalizedError {
    case message(String)

    var errorDescription: String? {
        switch self {
        case .message(let text): return text
        }
    }
}

/// Quản lý toàn bộ dữ liệu tài khoản, phê duyệt, phân quyền admin, phim & tập phim (lưu bền vững bằng JSON cục bộ).
final class Store: ObservableObject {
    @Published private(set) var accounts: [UserAccount] = []
    @Published private(set) var movies: [Movie] = []
    @Published private(set) var currentUserId: UUID?

    private let dbURL: URL
    private let passwordSalt = "StreamBox.v2.Salt"

    init() {
        let baseDir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let appDir = baseDir.appendingPathComponent("StreamBox", isDirectory: true)
        try? FileManager.default.createDirectory(at: appDir, withIntermediateDirectories: true)
        self.dbURL = appDir.appendingPathComponent("streambox_db.json")

        load()
        ensureBootstrapData()
    }

    // MARK: - Trạng thái người dùng hiện tại

    var currentUser: UserAccount? {
        guard let id = currentUserId else { return nil }
        return accounts.first { $0.id == id && $0.status == .approved }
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

    var isUsingDefaultAdminPassword: Bool {
        guard let admin = accounts.first(where: { $0.username.lowercased() == "admin" && $0.role == .admin }) else {
            return false
        }
        return admin.passwordHash == hashPassword("admin123")
    }

    // MARK: - Đăng nhập / Đăng ký / Đăng xuất

    func register(username: String, password: String) -> Result<String, StoreError> {
        let cleanUser = username.trimmingCharacters(in: .whitespacesAndNewlines)
        guard cleanUser.count >= 3 else {
            return .failure(.message("Tên đăng nhập phải có ít nhất 3 ký tự."))
        }
        guard !cleanUser.contains(where: { $0.isWhitespace }) else {
            return .failure(.message("Tên đăng nhập không được chứa khoảng trắng."))
        }
        guard password.count >= 4 else {
            return .failure(.message("Mật khẩu phải có ít nhất 4 ký tự."))
        }
        if accounts.contains(where: { $0.username.lowercased() == cleanUser.lowercased() }) {
            return .failure(.message("Tên đăng nhập '\(cleanUser)' đã tồn tại."))
        }

        let newAccount = UserAccount(
            id: UUID(),
            username: cleanUser,
            passwordHash: hashPassword(password),
            role: .user,
            status: .pending,
            createdAt: Date(),
            myList: [],
            progress: [:]
        )
        accounts.append(newAccount)
        save()
        return .success("Đã gửi yêu cầu tạo tài khoản '\(cleanUser)'. Vui lòng chờ Admin duyệt trước khi đăng nhập.")
    }

    func login(username: String, password: String) -> Result<UserAccount, StoreError> {
        let cleanUser = username.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanUser.isEmpty, !password.isEmpty else {
            return .failure(.message("Vui lòng nhập đầy đủ tên đăng nhập và mật khẩu."))
        }
        guard let account = accounts.first(where: { $0.username.lowercased() == cleanUser.lowercased() }) else {
            return .failure(.message("Tài khoản không tồn tại."))
        }
        guard account.passwordHash == hashPassword(password) else {
            return .failure(.message("Mật khẩu không chính xác."))
        }

        switch account.status {
        case .pending:
            return .failure(.message("Tài khoản '\(account.username)' đang chờ Admin duyệt."))
        case .rejected:
            return .failure(.message("Tài khoản '\(account.username)' đã bị Admin từ chối."))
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
            return .failure(.message("Bạn chưa đăng nhập."))
        }
        guard accounts[idx].passwordHash == hashPassword(oldPassword) else {
            return .failure(.message("Mật khẩu hiện tại không đúng."))
        }
        guard newPassword.count >= 4 else {
            return .failure(.message("Mật khẩu mới phải có ít nhất 4 ký tự."))
        }
        accounts[idx].passwordHash = hashPassword(newPassword)
        save()
        return .success(())
    }

    // MARK: - Admin: Quản lý tài khoản & duyệt đăng ký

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
            return .failure(.message("Bạn không có quyền Admin."))
        }
        let cleanUser = username.trimmingCharacters(in: .whitespacesAndNewlines)
        guard cleanUser.count >= 3 else {
            return .failure(.message("Tên đăng nhập phải có ít nhất 3 ký tự."))
        }
        guard !cleanUser.contains(where: { $0.isWhitespace }) else {
            return .failure(.message("Tên đăng nhập không được chứa khoảng trắng."))
        }
        guard password.count >= 4 else {
            return .failure(.message("Mật khẩu phải có ít nhất 4 ký tự."))
        }
        if accounts.contains(where: { $0.username.lowercased() == cleanUser.lowercased() }) {
            return .failure(.message("Tên đăng nhập '\(cleanUser)' đã tồn tại."))
        }

        let admin = UserAccount(
            id: UUID(),
            username: cleanUser,
            passwordHash: hashPassword(password),
            role: .admin,
            status: .approved,
            createdAt: Date(),
            myList: [],
            progress: [:]
        )
        accounts.append(admin)
        save()
        return .success(admin)
    }

    func setRole(_ id: UUID, role: UserRole) -> Result<Void, StoreError> {
        guard isAdmin else { return .failure(.message("Bạn không có quyền Admin.")) }
        guard let idx = accounts.firstIndex(where: { $0.id == id }) else {
            return .failure(.message("Không tìm thấy tài khoản."))
        }
        if id == currentUserId && role != .admin {
            return .failure(.message("Không thể tự hạ quyền Admin của chính mình."))
        }
        if accounts[idx].role == .admin && role != .admin {
            let adminCount = accounts.filter { $0.role == .admin && $0.status == .approved }.count
            if adminCount <= 1 {
                return .failure(.message("Hệ thống phải có ít nhất 1 tài khoản Admin."))
            }
        }
        accounts[idx].role = role
        save()
        return .success(())
    }

    func deleteAccount(_ id: UUID) -> Result<Void, StoreError> {
        guard isAdmin else { return .failure(.message("Bạn không có quyền Admin.")) }
        guard id != currentUserId else {
            return .failure(.message("Không thể xóa tài khoản đang đăng nhập."))
        }
        guard let idx = accounts.firstIndex(where: { $0.id == id }) else {
            return .failure(.message("Không tìm thấy tài khoản."))
        }
        if accounts[idx].role == .admin && accounts[idx].status == .approved {
            let adminCount = accounts.filter { $0.role == .admin && $0.status == .approved }.count
            if adminCount <= 1 {
                return .failure(.message("Không thể xóa tài khoản Admin cuối cùng."))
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
        item.episodes.sort { $0.number < $1.number }
        movies.insert(item, at: 0)
        save()
    }

    func updateMovie(_ movie: Movie) {
        guard isAdmin, let idx = movies.firstIndex(where: { $0.id == movie.id }) else { return }
        var item = movie
        item.episodes.sort { $0.number < $1.number }
        movies[idx] = item
        save()
    }

    func deleteMovie(_ id: UUID) {
        guard isAdmin else { return }
        movies.removeAll { $0.id == id }
        for i in accounts.indices {
            accounts[i].myList.removeAll { $0 == id }
        }
        save()
    }

    func addEpisode(to movieId: UUID, episode: Episode) {
        guard isAdmin, let idx = movies.firstIndex(where: { $0.id == movieId }) else { return }
        movies[idx].type = .series
        movies[idx].episodes.append(episode)
        movies[idx].episodes.sort { $0.number < $1.number }
        save()
    }

    func updateEpisode(in movieId: UUID, episode: Episode) {
        guard isAdmin,
              let mIdx = movies.firstIndex(where: { $0.id == movieId }),
              let eIdx = movies[mIdx].episodes.firstIndex(where: { $0.id == episode.id }) else { return }
        movies[mIdx].episodes[eIdx] = episode
        movies[mIdx].episodes.sort { $0.number < $1.number }
        save()
    }

    func deleteEpisode(in movieId: UUID, episodeId: UUID) {
        guard isAdmin, let mIdx = movies.firstIndex(where: { $0.id == movieId }) else { return }
        movies[mIdx].episodes.removeAll { $0.id == episodeId }
        save()
    }

    // MARK: - Danh sách của tôi & Tiến độ xem (theo từng tài khoản)

    private var currentUserIndex: Int? {
        guard let id = currentUserId else { return nil }
        return accounts.firstIndex { $0.id == id }
    }

    var myListMovies: [Movie] {
        guard let user = currentUser else { return [] }
        return user.myList.compactMap { id in movies.first { $0.id == id } }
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

    func progress(forKey key: String) -> Double {
        currentUser?.progress[key] ?? 0
    }

    func progress(for movie: Movie, episode: Episode? = nil) -> Double {
        let key = episode.map { "\(movie.id.uuidString):\($0.id.uuidString)" } ?? movie.id.uuidString
        return progress(forKey: key)
    }

    func setProgress(forKey key: String, seconds: Double) {
        guard let idx = currentUserIndex, seconds.isFinite else { return }
        accounts[idx].progress[key] = max(0, seconds)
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
            return PlaybackRequest(movieId: movie.id, movieTitle: movie.title, episode: nil, streamURL: url)
        case .series:
            let eps = movie.sortedEpisodes
            if let started = eps.last(where: { progress(for: movie, episode: $0) > 1 }), let url = started.videoURL {
                return PlaybackRequest(movieId: movie.id, movieTitle: movie.title, episode: started, streamURL: url)
            }
            if let first = eps.first(where: { $0.videoURL != nil }), let url = first.videoURL {
                return PlaybackRequest(movieId: movie.id, movieTitle: movie.title, episode: first, streamURL: url)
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
        return PlaybackRequest(movieId: movie.id, movieTitle: movie.title, episode: next, streamURL: url)
    }

    // MARK: - Lưu & Tải JSON

    private func hashPassword(_ password: String) -> String {
        let digest = SHA256.hash(data: Data((passwordSalt + password).utf8))
        return digest.map { String(format: "%02x", $0) }.joined()
    }

    private func ensureBootstrapData() {
        var dirty = false
        if !accounts.contains(where: { $0.role == .admin && $0.status == .approved }) {
            let defaultAdmin = UserAccount(
                id: UUID(),
                username: "admin",
                passwordHash: hashPassword("admin123"),
                role: .admin,
                status: .approved,
                createdAt: Date(),
                myList: [],
                progress: [:]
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
        }
    }

    private func save() {
        let db = AppDatabase(accounts: accounts, movies: movies, currentUserId: currentUserId)
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted]
        if let data = try? encoder.encode(db) {
            try? data.write(to: dbURL, options: .atomic)
        }
    }
}
