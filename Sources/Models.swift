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
    var thumbnailURLString: String

    init(
        id: UUID = UUID(),
        season: Int = 1,
        number: Int,
        title: String,
        duration: String = "45p",
        durationMinutes: Int = 45,
        overview: String = "",
        videoURLString: String,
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
        self.thumbnailURLString = thumbnailURLString
    }

    var videoURL: URL? {
        let trimmed = videoURLString.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        return URL(string: trimmed)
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
    var episodes: [Episode]
    var posterURLString: String
    var backdropURLString: String
    var colorHexes: [String]
    var isTop10: Bool
    var isRecentlyAdded: Bool
    var isOnlyOnLyCute: Bool
    var hasDolbyVision: Bool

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
        episodes: [Episode] = [],
        posterURLString: String = "",
        backdropURLString: String = "",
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
        self.episodes = episodes
        self.posterURLString = posterURLString
        self.backdropURLString = backdropURLString
        self.colorHexes = colorHexes
        self.isTop10 = isTop10
        self.isRecentlyAdded = isRecentlyAdded
        self.isOnlyOnLyCute = isOnlyOnLyCute
        self.hasDolbyVision = hasDolbyVision
    }

    var colors: [Color] {
        let list = colorHexes.isEmpty ? ["E50914", "1A1A1A"] : colorHexes
        return list.map { Color(hex: $0) }
    }

    var posterURL: URL? {
        let trimmed = posterURLString.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        return URL(string: trimmed)
    }

    var backdropURL: URL? {
        let trimmed = backdropURLString.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty, let url = URL(string: trimmed) { return url }
        return posterURL
    }

    var singleVideoURL: URL? {
        let trimmed = videoURLString.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        return URL(string: trimmed)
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
    static let lcSurface = Color(hex: "1A1A1A")
    static let lcCard = Color(hex: "222222")
}
