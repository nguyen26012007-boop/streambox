import SwiftUI
import WebKit
import UIKit
import UniformTypeIdentifiers
import AVFoundation
import CoreTransferable

// MARK: - Trích xuất YouTube Video ID & Thumbnail

enum YouTubeHelper {
    /// Nhận diện hầu hết các định dạng link YouTube (watch, youtu.be, shorts, embed, live, hoặc ID 11 ký tự).
    static func extractVideoID(from raw: String) -> String? {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        // Trường hợp nhập thẳng 11 ký tự Video ID
        if trimmed.count == 11,
           trimmed.range(of: "^[A-Za-z0-9_-]{11}$", options: .regularExpression) != nil {
            return trimmed
        }

        guard let url = URL(string: trimmed),
              let host = url.host?.lowercased() else {
            return nil
        }

        let validHosts = [
            "youtube.com", "www.youtube.com", "m.youtube.com",
            "youtu.be", "www.youtu.be", "youtube-nocookie.com", "www.youtube-nocookie.com"
        ]
        guard validHosts.contains(host) else { return nil }

        // Dạng https://youtu.be/<ID>
        if host.contains("youtu.be") {
            let candidate = url.pathComponents.dropFirst().first ?? ""
            return sanitizeID(candidate)
        }

        // Dạng https://www.youtube.com/watch?v=<ID>
        if let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
           let v = components.queryItems?.first(where: { $0.name == "v" })?.value,
           let id = sanitizeID(v) {
            return id
        }

        // Dạng /embed/<ID>, /shorts/<ID>, /live/<ID>, /v/<ID>
        let pathParts = url.pathComponents.filter { $0 != "/" }
        if pathParts.count >= 2 {
            let first = pathParts[0].lowercased()
            if ["embed", "shorts", "live", "v"].contains(first),
               let id = sanitizeID(pathParts[1]) {
                return id
            }
        }
        return nil
    }

    private static func sanitizeID(_ value: String) -> String? {
        let cleaned = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard cleaned.count == 11,
              cleaned.range(of: "^[A-Za-z0-9_-]{11}$", options: .regularExpression) != nil else {
            return nil
        }
        return cleaned
    }

    static func thumbnailURL(videoID: String) -> URL? {
        URL(string: "https://img.youtube.com/vi/\(videoID)/hqdefault.jpg")
    }

    static func watchURL(videoID: String) -> URL? {
        URL(string: "https://www.youtube.com/watch?v=\(videoID)")
    }
}

// MARK: - Lưu ảnh cục bộ (Banner / Poster tải lên từ Thư viện ảnh iPhone)

enum LocalImageStore {
    private static var imagesDir: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let dir = base.appendingPathComponent("LyCute/Images", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    /// Nén ảnh (tối đa 1280px) và lưu thành JPEG cục bộ, trả về tên file để lưu trong Movie.
    static func saveImageData(_ data: Data, maxDimension: CGFloat = 1280) -> String? {
        guard let image = UIImage(data: data) else { return nil }
        let resized = resizeImage(image, maxDimension: maxDimension)
        guard let jpeg = resized.jpegData(compressionQuality: 0.82) else { return nil }
        let filename = "\(UUID().uuidString).jpg"
        let url = imagesDir.appendingPathComponent(filename)
        do {
            try jpeg.write(to: url, options: .atomic)
            return filename
        } catch {
            return nil
        }
    }

    static func loadUIImage(filename: String) -> UIImage? {
        let trimmed = filename.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        let url = imagesDir.appendingPathComponent(trimmed)
        guard let data = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: data)
    }

    static func deleteImage(filename: String) {
        let trimmed = filename.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let url = imagesDir.appendingPathComponent(trimmed)
        try? FileManager.default.removeItem(at: url)
    }

    private static func resizeImage(_ image: UIImage, maxDimension: CGFloat) -> UIImage {
        let size = image.size
        let longest = max(size.width, size.height)
        guard longest > maxDimension, longest > 0 else { return image }
        let scale = maxDimension / longest
        let newSize = CGSize(width: size.width * scale, height: size.height * scale)
        let renderer = UIGraphicsImageRenderer(size: newSize)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: newSize))
        }
    }
}

// MARK: - Lưu video phim cục bộ (tải từ ứng dụng Tệp hoặc Thư viện ảnh, copy trực tiếp trên đĩa không tốn RAM)

enum LocalVideoStore {
    private static var videosDir: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let dir = base.appendingPathComponent("LyCute/Videos", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    static func fileURL(filename: String) -> URL {
        videosDir.appendingPathComponent(filename)
    }

    static func existingFileURL(filename: String) -> URL? {
        let trimmed = filename.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        let url = fileURL(filename: trimmed)
        return FileManager.default.fileExists(atPath: url.path) ? url : nil
    }

    /// Sao chép trực tiếp file video trên ổ đĩa (hỗ trợ cả security-scoped URL từ ứng dụng Tệp).
    static func copyVideo(from sourceURL: URL) -> String? {
        let accessing = sourceURL.startAccessingSecurityScopedResource()
        defer {
            if accessing { sourceURL.stopAccessingSecurityScopedResource() }
        }
        let ext = sourceURL.pathExtension.isEmpty ? "mp4" : sourceURL.pathExtension.lowercased()
        let filename = "\(UUID().uuidString).\(ext)"
        let dest = fileURL(filename: filename)
        do {
            if FileManager.default.fileExists(atPath: dest.path) {
                try FileManager.default.removeItem(at: dest)
            }
            try FileManager.default.copyItem(at: sourceURL, to: dest)
            return filename
        } catch {
            return nil
        }
    }

    static func deleteVideo(filename: String) {
        let trimmed = filename.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        try? FileManager.default.removeItem(at: fileURL(filename: trimmed))
    }

    static func fileSizeDescription(filename: String) -> String? {
        guard let url = existingFileURL(filename: filename),
              let attrs = try? FileManager.default.attributesOfItem(atPath: url.path),
              let size = attrs[.size] as? Int64 else { return nil }
        return ByteCountFormatter.string(fromByteCount: size, countStyle: .file)
    }

    /// Đọc nhanh thời lượng (phút) từ file video đã tải lên.
    static func durationMinutes(filename: String) async -> Int? {
        guard let url = existingFileURL(filename: filename) else { return nil }
        let asset = AVURLAsset(url: url)
        guard let cmDuration = try? await asset.load(.duration) else { return nil }
        let seconds = cmDuration.seconds
        guard seconds.isFinite, seconds > 0 else { return nil }
        return max(1, Int(round(seconds / 60.0)))
    }
}

/// Transferable copy trực tiếp video từ Thư viện ảnh iPhone sang đĩa cục bộ (tránh tràn bộ nhớ RAM với phim dung lượng lớn).
struct PickedMovieFile: Transferable {
    let filename: String

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(contentType: .movie) { exported in
            SentTransferredFile(LocalVideoStore.fileURL(filename: exported.filename))
        } importing: { received in
            guard let saved = LocalVideoStore.copyVideo(from: received.file) else {
                throw CocoaError(.fileWriteUnknown)
            }
            return PickedMovieFile(filename: saved)
        }
    }
}

/// View hiển thị ảnh thông minh: ưu tiên file ảnh cục bộ (từ PhotosPicker), sau đó tới URL HTTPS.
struct SmartArtworkImage: View {
    let localFilename: String
    let remoteURL: URL?

    var body: some View {
        if let uiImage = LocalImageStore.loadUIImage(filename: localFilename) {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()
        } else if let url = remoteURL {
            AsyncImage(url: url) { phase in
                if case .success(let image) = phase {
                    image
                        .resizable()
                        .scaledToFill()
                }
            }
        }
    }
}

// MARK: - Trình phát Trailer YouTube nhúng trực tiếp trong app (WKWebView)

struct YouTubeEmbedWebView: UIViewRepresentable {
    let videoID: String

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        config.allowsPictureInPictureMediaPlayback = true

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.backgroundColor = .black
        webView.isOpaque = false
        webView.scrollView.isScrollEnabled = false
        webView.scrollView.bounces = false
        loadVideo(in: webView)
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    private func loadVideo(in webView: WKWebView) {
        let html = """
        <!DOCTYPE html>
        <html>
        <head>
          <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
          <style>
            html, body { margin: 0; padding: 0; width: 100%; height: 100%; background: #000; overflow: hidden; }
            iframe { position: absolute; top: 0; left: 0; width: 100%; height: 100%; border: 0; }
          </style>
        </head>
        <body>
          <iframe
            src="https://www.youtube-nocookie.com/embed/\(videoID)?playsinline=1&autoplay=1&rel=0&modestbranding=1&fs=1"
            referrerpolicy="strict-origin-when-cross-origin"
            allow="autoplay; encrypted-media; fullscreen; picture-in-picture"
            allowfullscreen>
          </iframe>
        </body>
        </html>
        """
        webView.loadHTMLString(html, baseURL: URL(string: "https://www.youtube-nocookie.com"))
    }
}

struct TrailerPlaybackRequest: Identifiable, Hashable {
    let id = UUID()
    let movieId: UUID
    let movieTitle: String
    let trailerURLString: String

    var youtubeVideoID: String? {
        YouTubeHelper.extractVideoID(from: trailerURLString)
    }

    var directStreamURL: URL? {
        guard youtubeVideoID == nil else { return nil }
        let trimmed = trailerURLString.trimmingCharacters(in: .whitespacesAndNewlines)
        return URL(string: trimmed)
    }
}

struct YouTubeTrailerSheetView: View {
    let request: TrailerPlaybackRequest
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @State private var swipeBackOffset: CGFloat = 0

    var body: some View {
        let isVi = store.language == .vi
        ZStack(alignment: .top) {
            Color.black.ignoresSafeArea()

            VStack(spacing: 0) {
                // Thanh trên chuẩn xoay ngang: Nút X lớn 44x44 dễ bấm trong Safe Area + Tiêu đề căn giữa + Mở YouTube
                HStack(spacing: 12) {
                    Button(action: closeSheet) {
                        Image(systemName: "xmark")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 44, height: 44)
                            .background(Color.white.opacity(0.14))
                            .overlay(Circle().stroke(Color.white.opacity(0.24), lineWidth: 1))
                            .clipShape(Circle())
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(store.l10n.close)

                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 6) {
                            Text("YOUTUBE")
                                .font(.system(size: 9.5, weight: .black))
                                .tracking(1.2)
                                .foregroundColor(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.lcRed)
                                .cornerRadius(3)
                            Text(isVi ? "CHÍNH CHỦ" : "OFFICIAL")
                                .font(.system(size: 9.5, weight: .bold))
                                .tracking(1.0)
                                .foregroundColor(.white.opacity(0.7))
                        }
                        Text(request.movieTitle)
                            .font(.lcBold(14.5))
                            .foregroundColor(.white)
                            .lineLimit(1)
                    }

                    Spacer(minLength: 10)

                    if let ytID = request.youtubeVideoID, let watchURL = YouTubeHelper.watchURL(videoID: ytID) {
                        Button {
                            openURL(watchURL)
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: "arrow.up.right.square")
                                Text("YouTube")
                            }
                            .font(.lcBold(12))
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Color(hex: "262626"))
                            .overlay(Capsule().stroke(Color.white.opacity(0.18), lineWidth: 1))
                            .clipShape(Capsule())
                            .contentShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 8)
                .background(Color.black.opacity(0.92))
                .overlay(alignment: .bottom) {
                    Rectangle().fill(Color.white.opacity(0.10)).frame(height: 1)
                }
                .zIndex(20)

                ZStack(alignment: .leading) {
                    if let ytID = request.youtubeVideoID {
                        YouTubeEmbedWebView(videoID: ytID)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .background(Color.black)
                    } else {
                        VStack(spacing: 12) {
                            Image(systemName: "exclamationmark.triangle")
                                .font(.largeTitle)
                                .foregroundColor(.orange)
                            Text(isVi ? "Link trailer YouTube không hợp lệ." : "Invalid YouTube trailer URL.")
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }

                    // Dải bắt cử chỉ vuốt từ cạnh trái sang phải để thoát (không bị WKWebView nuốt thao tác)
                    Color.clear
                        .frame(width: 34)
                        .frame(maxHeight: .infinity)
                        .contentShape(Rectangle())
                        .gesture(
                            DragGesture(minimumDistance: 18, coordinateSpace: .local)
                                .onChanged { value in
                                    let dx = value.translation.width
                                    let dy = abs(value.translation.height)
                                    if dx > 0 && dx > dy * 1.2 {
                                        swipeBackOffset = min(140, dx)
                                    } else {
                                        swipeBackOffset = 0
                                    }
                                }
                                .onEnded { value in
                                    let dx = value.translation.width
                                    let dy = abs(value.translation.height)
                                    let predicted = value.predictedEndTranslation.width
                                    if dx > dy * 1.1 && (dx >= 70 || predicted >= 130) {
                                        swipeBackOffset = 0
                                        closeSheet()
                                    } else {
                                        withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                                            swipeBackOffset = 0
                                        }
                                    }
                                }
                        )
                }
            }

            if swipeBackOffset > 8 {
                VStack {
                    Spacer()
                    HStack {
                        HStack(spacing: 6) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .bold))
                            Text(isVi ? "Thoát" : "Exit")
                                .font(.lcBold(12.5))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(swipeBackOffset >= 70 ? Color.lcRed : Color.black.opacity(0.75))
                        .overlay(Capsule().stroke(Color.white.opacity(0.28), lineWidth: 1))
                        .clipShape(Capsule())
                        .padding(.leading, min(28, 10 + swipeBackOffset * 0.22))
                        Spacer()
                    }
                    Spacer()
                }
                .allowsHitTesting(false)
                .zIndex(30)
            }
        }
        .offset(x: swipeBackOffset * 0.32)
        .statusBarHidden(true)
        .persistentSystemOverlays(.hidden)
        .onAppear {
            OrientationManager.enterLandscapePlayer()
        }
        .onDisappear {
            OrientationManager.exitToPortrait()
        }
    }

    private func closeSheet() {
        OrientationManager.exitToPortrait()
        dismiss()
    }
}
