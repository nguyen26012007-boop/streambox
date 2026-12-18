import SwiftUI

struct Movie: Identifiable, Hashable {
    let id: Int
    let title: String
    let year: Int
    let rating: String
    let genre: String
    let duration: String
    let overview: String
    let streamURL: URL
    let colorHexes: [String]

    var colors: [Color] { colorHexes.map { Color(hex: $0) } }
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
}
