import SwiftUI

enum UserRole: String, Codable, CaseIterable {
    case user
    case admin

    var displayName: String {
        switch self {
        case .user: return "Thành viên"
        case .admin: return "Admin"
        }
    }
}

enum AccountStatus: String, Codable {
    case pending
    case approved
    case rejected

    var displayName: String {
        switch self {
        case .pending: return "Chờ duyệt"
        case .approved: return "Đã duyệt"
        case .rejected: return "Từ chối"
        }
    }
}

struct UserAccount: Identifiable, Codable, Hashable {
    let id: UUID
    var username: String
    var passwordHash: String
    var role: UserRole
    var status: AccountStatus
    let createdAt: Date
    var myList: [UUID]
    var progress: [String: Double]
}

enum MovieType: String, Codable, CaseIterable {
    case single
    case series

    var displayName: String {
        switch self {
        case .single: return "Phim dài (1 tập)"
        case .series: return "Phim tập (nhiều tập)"
        }
    }

    var shortBadge: String {
        switch self {
        case .single: return "PHIM DÀI"
        case .series: return "PHIM TẬP"
        }
    }
}

struct Episode: Identifiable, Codable, Hashable {
    var id: UUID
    var number: Int
    var title: String
    var duration: String
    var overview: String
    var videoURLString: String

    init(
        id: UUID = UUID(),
        number: Int,
        title: String,
        duration: String = "45 phút",
        overview: String = "",
        videoURLString: String
    ) {
        self.id = id
        self.number = number
        self.title = title
        self.duration = duration
        self.overview = overview
        self.videoURLString = videoURLString
    }

    var videoURL: URL? {
        let trimmed = videoURLString.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        return URL(string: trimmed)
    }
}

struct Movie: Identifiable, Codable, Hashable {
    var id: UUID
    var title: String
    var year: Int
    var rating: String
    var genre: String
    var duration: String
    var overview: String
    var type: MovieType
    var videoURLString: String
    var episodes: [Episode]
    var posterURLString: String
    var colorHexes: [String]

    init(
        id: UUID = UUID(),
        title: String,
        year: Int,
        rating: String = "T13",
        genre: String,
        duration: String,
        overview: String,
        type: MovieType = .single,
        videoURLString: String = "",
        episodes: [Episode] = [],
        posterURLString: String = "",
        colorHexes: [String] = ["E50914", "1A1A1A"]
    ) {
        self.id = id
        self.title = title
        self.year = year
        self.rating = rating
        self.genre = genre
        self.duration = duration
        self.overview = overview
        self.type = type
        self.videoURLString = videoURLString
        self.episodes = episodes
        self.posterURLString = posterURLString
        self.colorHexes = colorHexes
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

    var singleVideoURL: URL? {
        let trimmed = videoURLString.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        return URL(string: trimmed)
    }

    var sortedEpisodes: [Episode] {
        episodes.sorted { $0.number < $1.number }
    }

    var infoSummary: String {
        switch type {
        case .single:
            return duration.isEmpty ? "Phim dài" : duration
        case .series:
            let count = episodes.count
            return count > 0 ? "\(count) tập" : "Chưa có tập"
        }
    }
}

struct PlaybackRequest: Identifiable, Hashable {
    let id = UUID()
    let movieId: UUID
    let movieTitle: String
    let episode: Episode?
    let streamURL: URL

    var displayTitle: String {
        if let ep = episode {
            return "\(movieTitle) • Tập \(ep.number): \(ep.title)"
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
    case emerald = "Xanh lá"
    case crimson = "Đỏ Netflix"
    case ocean = "Xanh dương"
    case violet = "Tím đậm"
    case amber = "Vàng hổ phách"
    case slate = "Xám tro"

    var id: String { rawValue }

    var hexes: [String] {
        switch self {
        case .emerald: return ["2E8B57", "0B3D2E"]
        case .crimson: return ["C0392B", "2C1810"]
        case .ocean: return ["1F6FEB", "0A1330"]
        case .violet: return ["8E44AD", "2B1138"]
        case .amber: return ["F39C12", "3D2600"]
        case .slate: return ["4A5568", "1A202C"]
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

    static let sbRed = Color(hex: "E50914")
    static let sbBackground = Color(hex: "141414")
    static let sbSurface = Color(hex: "1F1F1F")
}
