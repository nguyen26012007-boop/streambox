import Foundation

struct SampleStream: Identifiable {
    let id = UUID()
    let name: String
    let url: String
}

enum MockData {
    static let sampleStreamURLs: [SampleStream] = [
        SampleStream(name: "HLS Mux Test (Đa luồng)", url: "https://test-streams.mux.dev/x36xhzz/x36xhzz.m3u8"),
        SampleStream(name: "Tears of Steel (MP4 HD)", url: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/TearsOfSteel.mp4"),
        SampleStream(name: "Sintel (MP4 HD)", url: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/Sintel.mp4"),
        SampleStream(name: "Big Buck Bunny (MP4 HD)", url: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4")
    ]

    /// Không nạp phim demo giả lập — toàn bộ danh sách phim được đồng bộ từ API có video thật hoặc do Admin đăng.
    static let movies: [Movie] = []
}
