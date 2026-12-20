import SwiftUI

enum UserRole: String, Codable, CaseIterable {
    case user
    case admin

    func label(_ lang: AppLanguage) -> String {
        switch self {
        case .user: return lang == .vi ? "Thành viên" : "Member"
        case .admin: return "Admin"
        }
    }
}

enum AccountStatus: String, Codable {
    case pending
    case approved
    case rejected
}

enum AppIconOption: String, Codable, CaseIterable, Identifiable {
    case classic = "classic"
    case play = "play"
    case tv = "tv"
    case orbit = "orbit"
    case popcorn = "popcorn"

    var id: String { rawValue }

    /// Tên Alternate Icon đúng với Asset Catalog (`nil` = icon chính `AppIcon`).
    var alternateIconName: String? {
        switch self {
        case .classic: return nil
        case .play: return "AppIconPlay"
        case .tv: return "AppIconTV"
        case .orbit: return "AppIconOrbit"
        case .popcorn: return "AppIconPopcorn"
        }
    }

    /// Tên ImageSet dùng hiển thị xem trước trong Cài đặt & thanh tiêu đề.
    var previewImageName: String {
        switch self {
        case .classic: return "LogoClassic"
        case .play: return "LogoPlay"
        case .tv: return "LogoTV"
        case .orbit: return "LogoOrbit"
        case .popcorn: return "LogoPopcorn"
        }
    }

    func displayName(_ lang: AppLanguage) -> String {
        switch self {
        case .classic: return lang == .vi ? "Cuộn phim N" : "Classic Filmstrip"
        case .play: return lang == .vi ? "Nút Play Đỏ" : "Crimson Play"
        case .tv: return lang == .vi ? "TV Cổ Điển" : "Retro TV"
        case .orbit: return lang == .vi ? "Quỹ Đạo Sao" : "Orbit Star"
        case .popcorn: return lang == .vi ? "Bắp Rang Bơ" : "Cinema Popcorn"
        }
    }
}

enum AvatarPreset: String, Codable, CaseIterable, Identifiable {
    case noir = "noir"
    case crimson = "crimson"
    case midnight = "midnight"
    case emerald = "emerald"
    case violet = "violet"
    case gold = "gold"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .noir: return "face.smiling.inverse"
        case .crimson: return "flame.fill"
        case .midnight: return "moon.stars.fill"
        case .emerald: return "sparkles"
        case .violet: return "crown.fill"
        case .gold: return "star.fill"
        }
    }

    var colors: [Color] {
        switch self {
        case .noir: return [Color(hex: "3D3D3D"), Color(hex: "141414")]
        case .crimson: return [Color(hex: "E50914"), Color(hex: "5E0408")]
        case .midnight: return [Color(hex: "1F6FEB"), Color(hex: "0A1D4D")]
        case .emerald: return [Color(hex: "10B981"), Color(hex: "064E3B")]
        case .violet: return [Color(hex: "9333EA"), Color(hex: "3B0764")]
        case .gold: return [Color(hex: "F59E0B"), Color(hex: "78350F")]
        }
    }
}

enum UserRating: String, Codable {
    case dislike
    case like
    case love
}

struct UserAccount: Identifiable, Codable, Hashable {
    let id: UUID
    var username: String
    var displayName: String
    var passwordHash: String
    var role: UserRole
    var status: AccountStatus
    let createdAt: Date
    var avatar: AvatarPreset
    var profilePIN: String
    var autoplayNextEpisode: Bool
    var autoplayPreviews: Bool
    var preferredAudioSubtitle: String
    var myList: [UUID]
    var downloadedIds: [UUID]
    var ratings: [UUID: UserRating]
    var progress: [String: Double]
    var watchedTrailers: [UUID]

    var shownName: String {
        let trimmed = displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? username : trimmed
    }

    init(
        id: UUID = UUID(),
        username: String,
        displayName: String = "",
        passwordHash: String,
        role: UserRole,
        status: AccountStatus,
        createdAt: Date = Date(),
        avatar: AvatarPreset = .noir,
        profilePIN: String = "",
        autoplayNextEpisode: Bool = true,
        autoplayPreviews: Bool = true,
        preferredAudioSubtitle: String = "Tiếng Việt, English",
        myList: [UUID] = [],
        downloadedIds: [UUID] = [],
        ratings: [UUID: UserRating] = [:],
        progress: [String: Double] = [:],
        watchedTrailers: [UUID] = []
    ) {
        self.id = id
        self.username = username
        self.displayName = displayName.isEmpty ? username : displayName
        self.passwordHash = passwordHash
        self.role = role
        self.status = status
        self.createdAt = createdAt
        self.avatar = avatar
        self.profilePIN = profilePIN
        self.autoplayNextEpisode = autoplayNextEpisode
        self.autoplayPreviews = autoplayPreviews
        self.preferredAudioSubtitle = preferredAudioSubtitle
        self.myList = myList
        self.downloadedIds = downloadedIds
        self.ratings = ratings
        self.progress = progress
        self.watchedTrailers = watchedTrailers
    }
}

enum MovieType: String, Codable, CaseIterable {
    case single
    case series
}

struct Episode: Identifiable, Codable, Hashable {
    var id: UUID
    var season: Int
    var number: Int
    var title: String
    var duration: String
    var durationMinutes: Int
    var overview: String
    var videoURLString: String
    var localVideoFilename: String
    var thumbnailURLString: String

    enum CodingKeys: String, CodingKey {
        case id, season, number, title, duration, durationMinutes
        case overview, videoURLString, localVideoFilename, thumbnailURLString
    }

    init(
        id: UUID = UUID(),
        season: Int = 1,
        number: Int,
        title: String,
        duration: String = "45p",
        durationMinutes: Int = 45,
        overview: String = "",
        videoURLString: String = "",
        localVideoFilename: String = "",
        thumbnailURLString: String = ""
    ) {
        self.id = id
        self.season = max(1, season)
        self.number = max(1, number)
        self.title = title
        self.duration = duration
        self.durationMinutes = max(1, durationMinutes)
        self.overview = overview
        self.videoURLString = videoURLString
        self.localVideoFilename = localVideoFilename
        self.thumbnailURLString = thumbnailURLString
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        season = try c.decodeIfPresent(Int.self, forKey: .season) ?? 1
        number = try c.decodeIfPresent(Int.self, forKey: .number) ?? 1
        title = try c.decodeIfPresent(String.self, forKey: .title) ?? ""
        duration = try c.decodeIfPresent(String.self, forKey: .duration) ?? "45p"
        durationMinutes = try c.decodeIfPresent(Int.self, forKey: .durationMinutes) ?? 45
        overview = try c.decodeIfPresent(String.self, forKey: .overview) ?? ""
        videoURLString = try c.decodeIfPresent(String.self, forKey: .videoURLString) ?? ""
        localVideoFilename = try c.decodeIfPresent(String.self, forKey: .localVideoFilename) ?? ""
        thumbnailURLString = try c.decodeIfPresent(String.self, forKey: .thumbnailURLString) ?? ""
    }

    var videoURL: URL? {
        if let local = LocalVideoStore.existingFileURL(filename: localVideoFilename) {
            return local
        }
        let trimmed = videoURLString.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        return URL(string: trimmed)
    }

    var isLocalVideo: Bool {
        LocalVideoStore.existingFileURL(filename: localVideoFilename) != nil
    }

    var thumbnailURL: URL? {
        let trimmed = thumbnailURLString.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        return URL(string: trimmed)
    }

    var shortCode: String {
        "P\(season):T\(number)"
    }
}

struct Movie: Identifiable, Codable, Hashable {
    var id: UUID
    var title: String
    var tagline: String
    var year: Int
    var rating: String
    var genre: String
    var tags: [String]
    var duration: String
    var durationMinutes: Int
    var overview: String
    var cast: String
    var creator: String
    var type: MovieType
    var videoURLString: String
    var localVideoFilename: String
    var episodes: [Episode]
    var posterURLString: String
    var backdropURLString: String
    var localPosterFilename: String
    var localBannerFilename: String
    var trailerURLString: String
    var colorHexes: [String]
    var isTop10: Bool
    var isRecentlyAdded: Bool
    var isOnlyOnLyCute: Bool
    var hasDolbyVision: Bool

    enum CodingKeys: String, CodingKey {
        case id, title, tagline, year, rating, genre, tags, duration, durationMinutes
        case overview, cast, creator, type, videoURLString, localVideoFilename, episodes
        case posterURLString, backdropURLString, localPosterFilename, localBannerFilename
        case trailerURLString, colorHexes, isTop10, isRecentlyAdded, isOnlyOnLyCute, hasDolbyVision
    }

    init(
        id: UUID = UUID(),
        title: String,
        tagline: String = "",
        year: Int,
        rating: String = "T16",
        genre: String,
        tags: [String] = [],
        duration: String = "90p",
        durationMinutes: Int = 90,
        overview: String,
        cast: String = "",
        creator: String = "",
        type: MovieType = .single,
        videoURLString: String = "",
        localVideoFilename: String = "",
        episodes: [Episode] = [],
        posterURLString: String = "",
        backdropURLString: String = "",
        localPosterFilename: String = "",
        localBannerFilename: String = "",
        trailerURLString: String = "",
        colorHexes: [String] = ["E50914", "1A1A1A"],
        isTop10: Bool = false,
        isRecentlyAdded: Bool = false,
        isOnlyOnLyCute: Bool = false,
        hasDolbyVision: Bool = true
    ) {
        self.id = id
        self.title = title
        self.tagline = tagline
        self.year = year
        self.rating = rating
        self.genre = genre
        self.tags = tags.isEmpty ? [genre] : tags
        self.duration = duration
        self.durationMinutes = max(1, durationMinutes)
        self.overview = overview
        self.cast = cast
        self.creator = creator
        self.type = type
        self.videoURLString = videoURLString
        self.localVideoFilename = localVideoFilename
        self.episodes = episodes
        self.posterURLString = posterURLString
        self.backdropURLString = backdropURLString
        self.localPosterFilename = localPosterFilename
        self.localBannerFilename = localBannerFilename
        self.trailerURLString = trailerURLString
        self.colorHexes = colorHexes
        self.isTop10 = isTop10
        self.isRecentlyAdded = isRecentlyAdded
        self.isOnlyOnLyCute = isOnlyOnLyCute
        self.hasDolbyVision = hasDolbyVision
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        title = try c.decode(String.self, forKey: .title)
        tagline = try c.decodeIfPresent(String.self, forKey: .tagline) ?? ""
        year = try c.decodeIfPresent(Int.self, forKey: .year) ?? 2026
        rating = try c.decodeIfPresent(String.self, forKey: .rating) ?? "T16"
        genre = try c.decodeIfPresent(String.self, forKey: .genre) ?? ""
        tags = try c.decodeIfPresent([String].self, forKey: .tags) ?? []
        duration = try c.decodeIfPresent(String.self, forKey: .duration) ?? "90p"
        durationMinutes = try c.decodeIfPresent(Int.self, forKey: .durationMinutes) ?? 90
        overview = try c.decodeIfPresent(String.self, forKey: .overview) ?? ""
        cast = try c.decodeIfPresent(String.self, forKey: .cast) ?? ""
        creator = try c.decodeIfPresent(String.self, forKey: .creator) ?? ""
        type = try c.decodeIfPresent(MovieType.self, forKey: .type) ?? .single
        videoURLString = try c.decodeIfPresent(String.self, forKey: .videoURLString) ?? ""
        localVideoFilename = try c.decodeIfPresent(String.self, forKey: .localVideoFilename) ?? ""
        episodes = try c.decodeIfPresent([Episode].self, forKey: .episodes) ?? []
        posterURLString = try c.decodeIfPresent(String.self, forKey: .posterURLString) ?? ""
        backdropURLString = try c.decodeIfPresent(String.self, forKey: .backdropURLString) ?? ""
        localPosterFilename = try c.decodeIfPresent(String.self, forKey: .localPosterFilename) ?? ""
        localBannerFilename = try c.decodeIfPresent(String.self, forKey: .localBannerFilename) ?? ""
        trailerURLString = try c.decodeIfPresent(String.self, forKey: .trailerURLString) ?? ""
        colorHexes = try c.decodeIfPresent([String].self, forKey: .colorHexes) ?? ["E50914", "1A1A1A"]
        isTop10 = try c.decodeIfPresent(Bool.self, forKey: .isTop10) ?? false
        isRecentlyAdded = try c.decodeIfPresent(Bool.self, forKey: .isRecentlyAdded) ?? false
        isOnlyOnLyCute = try c.decodeIfPresent(Bool.self, forKey: .isOnlyOnLyCute) ?? false
        hasDolbyVision = try c.decodeIfPresent(Bool.self, forKey: .hasDolbyVision) ?? true
    }

    var colors: [Color] {
        let list = colorHexes.isEmpty ? ["E50914", "1A1A1A"] : colorHexes
        return list.map { Color(hex: $0) }
    }

    var posterURL: URL? {
        let trimmed = posterURLString.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty, let url = URL(string: trimmed) { return url }
        if !backdropURLString.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
           let url = URL(string: backdropURLString.trimmingCharacters(in: .whitespacesAndNewlines)) {
            return url
        }
        return youtubeThumbnailURL
    }

    var backdropURL: URL? {
        let trimmed = backdropURLString.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty, let url = URL(string: trimmed) { return url }
        if let ytThumb = youtubeThumbnailURL { return ytThumb }
        let pTrimmed = posterURLString.trimmingCharacters(in: .whitespacesAndNewlines)
        return pTrimmed.isEmpty ? nil : URL(string: pTrimmed)
    }

    var effectivePosterLocalFile: String {
        !localPosterFilename.isEmpty ? localPosterFilename : localBannerFilename
    }

    var effectiveBannerLocalFile: String {
        !localBannerFilename.isEmpty ? localBannerFilename : localPosterFilename
    }

    var youtubeTrailerID: String? {
        YouTubeHelper.extractVideoID(from: trailerURLString)
    }

    var youtubeThumbnailURL: URL? {
        youtubeTrailerID.flatMap { YouTubeHelper.thumbnailURL(videoID: $0) }
    }

    var hasTrailer: Bool {
        let trimmed = trailerURLString.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return false }
        return youtubeTrailerID != nil || URL(string: trimmed) != nil
    }

    var singleVideoURL: URL? {
        if let local = LocalVideoStore.existingFileURL(filename: localVideoFilename) {
            return local
        }
        let trimmed = videoURLString.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        return URL(string: trimmed)
    }

    var hasLocalVideo: Bool {
        if type == .single {
            return LocalVideoStore.existingFileURL(filename: localVideoFilename) != nil
        }
        return episodes.contains { $0.isLocalVideo }
    }

    var sortedEpisodes: [Episode] {
        episodes.sorted {
            if $0.season != $1.season { return $0.season < $1.season }
            return $0.number < $1.number
        }
    }

    var seasons: [Int] {
        let unique = Set(episodes.map(\.season))
        return unique.isEmpty ? [1] : unique.sorted()
    }

    func episodes(inSeason season: Int) -> [Episode] {
        sortedEpisodes.filter { $0.season == season }
    }

    func infoSummary(_ l10n: L10n) -> String {
        switch type {
        case .single:
            return duration.isEmpty ? "\(durationMinutes)p" : duration
        case .series:
            let sCount = Set(episodes.map(\.season)).count
            if sCount > 1 { return l10n.seasonsCount(sCount) }
            return l10n.episodesCount(episodes.count)
        }
    }
}

struct PlaybackRequest: Identifiable, Hashable {
    let id = UUID()
    let movieId: UUID
    let movieTitle: String
    let episode: Episode?
    let streamURL: URL
    let totalDurationMinutes: Int

    var displayTitle: String {
        if let ep = episode {
            return "\(ep.shortCode) \"\(ep.title)\""
        }
        return movieTitle
    }

    var progressKey: String {
        if let ep = episode {
            return "\(movieId.uuidString):\(ep.id.uuidString)"
        }
        return movieId.uuidString
    }
}

enum ColorPreset: String, CaseIterable, Identifiable {
    case crimson = "Đỏ LyCute"
    case olive = "Xanh Rêu Quân Sự"
    case ocean = "Xanh Đại Dương"
    case violet = "Tím Huyền Bí"
    case amber = "Vàng Điện Ảnh"
    case emerald = "Xanh Ngọc"

    var id: String { rawValue }

    var hexes: [String] {
        switch self {
        case .crimson: return ["B91C1C", "220808"]
        case .olive: return ["595B42", "1C1D16"]
        case .ocean: return ["1D4ED8", "09132E"]
        case .violet: return ["7E22CE", "1F0933"]
        case .amber: return ["B45309", "2A1405"]
        case .emerald: return ["047857", "05291E"]
        }
    }
}

extension Color {
    init(hex: String) {
        let s = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var v: UInt64 = 0
        Scanner(string: s).scanHexInt64(&v)
        self.init(
            red: Double((v >> 16) & 0xFF) / 255,
            green: Double((v >> 8) & 0xFF) / 255,
            blue: Double(v & 0xFF) / 255
        )
    }

    static let lcRed = Color(hex: "E50914")
    static let lcBackground = Color(hex: "000000")
    static let lcSurface = Color(hex: "141414")
    static let lcCard = Color(hex: "1F1F1F")
    static let lcCharcoal = Color(hex: "2B2B2B")
    static let lcMuted = Color(hex: "8C8C8C")
}
