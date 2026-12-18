import SwiftUI
import AVKit
import AVFoundation
import UIKit

/// Lớp hiển thị AVPlayerLayer thuần không kèm nút mặc định của iOS để phủ trọn vẹn giao diện Netflix giống ảnh #2.
struct VideoSurfaceView: UIViewRepresentable {
    let player: AVPlayer
    let videoGravity: AVLayerVideoGravity

    final class PlayerHostView: UIView {
        override static var layerClass: AnyClass { AVPlayerLayer.self }
        var playerLayer: AVPlayerLayer { layer as! AVPlayerLayer }
    }

    func makeUIView(context: Context) -> PlayerHostView {
        let view = PlayerHostView()
        view.backgroundColor = .black
        view.playerLayer.player = player
        view.playerLayer.videoGravity = videoGravity
        return view
    }

    func updateUIView(_ uiView: PlayerHostView, context: Context) {
        uiView.playerLayer.player = player
        uiView.playerLayer.videoGravity = videoGravity
    }
}

/// Trình phát video phong cách Netflix giống ảnh #2:
/// - Trên cùng: X đóng + tiêu đề tập, 3 nút đánh giá (👎 👍 👍👍), Cast / Fit-Fill / Khóa màn hình
/// - Trái: Thanh trượt độ sáng màn hình dọc kèm biểu tượng mặt trời
/// - Giữa: Tua lùi 10s — Phát/Tạm dừng — Tua tới 10s
/// - Dưới cùng: Thanh tua đỏ + thời gian còn lại + 5 nút (Lưu, Tốc độ, Các tập, Âm thanh & phụ đề, Tập tiếp theo)
struct PlayerView: View {
    let initialRequest: PlaybackRequest

    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss

    @State private var currentRequest: PlaybackRequest
    @State private var player = AVPlayer()
    @State private var isPlaying = true
    @State private var showControls = true
    @State private var isLocked = false
    @State private var fillScreen = false
    @State private var currentTime: Double = 0
    @State private var duration: Double = 1
    @State private var isScrubbing = false
    @State private var brightness: Double = Double(UIScreen.main.brightness)
    @State private var playbackRate: Float = 1.0
    @State private var timeObserver: Any?

    @State private var showEpisodesSheet = false
    @State private var showAudioSubsSheet = false
    @State private var toastMessage: String?

    private let rates: [Float] = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0]

    init(initialRequest: PlaybackRequest) {
        self.initialRequest = initialRequest
        _currentRequest = State(initialValue: initialRequest)
    }

    private var currentMovie: Movie? {
        store.movie(by: currentRequest.movieId)
    }

    private var nextRequest: PlaybackRequest? {
        store.nextEpisodeRequest(after: currentRequest)
    }

    var body: some View {
        let l10n = store.l10n
        ZStack {
            Color.black.ignoresSafeArea()

            VideoSurfaceView(
                player: player,
                videoGravity: fillScreen ? .resizeAspectFill : .resizeAspect
            )
            .ignoresSafeArea()
            .contentShape(Rectangle())
            .onTapGesture {
                withAnimation(.easeInOut(duration: 0.2)) {
                    showControls.toggle()
                }
            }

            if showControls {
                if isLocked {
                    lockedOverlay(l10n)
                } else {
                    controlsOverlay(l10n)
                }
            }

            if let toast = toastMessage {
                VStack {
                    Spacer()
                    Text(toast)
                        .font(.caption.bold())
                        .foregroundColor(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Color.black.opacity(0.8))
                        .clipShape(Capsule())
                        .padding(.bottom, 90)
                }
                .transition(.opacity)
            }
        }
        .statusBarHidden(true)
        .onAppear {
            loadStream(for: currentRequest)
        }
        .onDisappear {
            saveProgressAndCleanup()
        }
        .sheet(isPresented: $showEpisodesSheet) {
            episodesPickerSheet(l10n)
        }
        .sheet(isPresented: $showAudioSubsSheet) {
            audioSubtitleSheet(l10n)
        }
    }

    // MARK: - Controls Overlay (Ảnh #2)

    private func controlsOverlay(_ l10n: L10n) -> some View {
        let currentRating = currentMovie.flatMap { store.rating(for: $0) }
        return ZStack {
            Color.black.opacity(0.38).ignoresSafeArea()
                .allowsHitTesting(false)

            VStack(spacing: 0) {
                // TOP BAR
                HStack(spacing: 14) {
                    Button {
                        saveProgressAndCleanup()
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 22, weight: .medium))
                            .foregroundColor(.white)
                    }

                    Text(currentRequest.displayTitle)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white)
                        .lineLimit(1)

                    Spacer()

                    // 3 nút đánh giá tròn ở giữa trên cùng (giống ảnh #2)
                    if let movie = currentMovie {
                        HStack(spacing: 10) {
                            ratingCircle(icon: "hand.thumbsdown", active: currentRating == .dislike) {
                                store.setRating(.dislike, for: movie)
                            }
                            ratingCircle(icon: "hand.thumbsup", active: currentRating == .like) {
                                store.setRating(.like, for: movie)
                            }
                            ratingCircle(icon: "heart", active: currentRating == .love) {
                                store.setRating(.love, for: movie)
                            }
                        }
                    }

                    Spacer()

                    // Cast + Aspect Fill + Lock
                    HStack(spacing: 18) {
                        Image(systemName: "airplayvideo")
                            .font(.system(size: 19))
                            .foregroundColor(.white)

                        Button {
                            fillScreen.toggle()
                        } label: {
                            Image(systemName: fillScreen ? "arrow.down.right.and.arrow.up.left" : "rectangle.arrowtriangle.2.outward")
                                .font(.system(size: 18))
                                .foregroundColor(.white)
                        }

                        Button {
                            withAnimation { isLocked = true }
                        } label: {
                            Image(systemName: "lock")
                                .font(.system(size: 19))
                                .foregroundColor(.white)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)

                Spacer()

                // CENTER CONTROLS + LEFT BRIGHTNESS BAR
                ZStack {
                    // Thanh chỉnh độ sáng bên trái (Ảnh #2)
                    HStack {
                        VStack(spacing: 10) {
                            Image(systemName: "sun.max")
                                .font(.system(size: 18))
                                .foregroundColor(.white)
                            GeometryReader { geo in
                                ZStack(alignment: .bottom) {
                                    Capsule()
                                        .fill(Color.white.opacity(0.3))
                                        .frame(width: 4)
                                    Capsule()
                                        .fill(Color.white)
                                        .frame(width: 4, height: geo.size.height * CGFloat(max(0.05, min(1, brightness))))
                                }
                                .frame(maxWidth: .infinity)
                                .contentShape(Rectangle())
                                .gesture(
                                    DragGesture(minimumDistance: 0)
                                        .onChanged { value in
                                            let ratio = 1.0 - Double(value.location.y / max(1, geo.size.height))
                                            let clamped = max(0.05, min(1.0, ratio))
                                            brightness = clamped
                                            UIScreen.main.brightness = CGFloat(clamped)
                                        }
                                )
                            }
                            .frame(width: 28, height: 120)
                        }
                        .padding(.leading, 18)
                        Spacer()
                    }

                    // Nút tua lùi 10s — Pause/Play — Tua tới 10s
                    HStack(spacing: 56) {
                        Button { seekBy(-10) } label: {
                            Image(systemName: "gobackward.10")
                                .font(.system(size: 36, weight: .light))
                                .foregroundColor(.white)
                        }

                        Button { togglePlayPause() } label: {
                            Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                                .font(.system(size: 46))
                                .foregroundColor(.white)
                                .frame(width: 56, height: 56)
                        }

                        Button { seekBy(10) } label: {
                            Image(systemName: "goforward.10")
                                .font(.system(size: 36, weight: .light))
                                .foregroundColor(.white)
                        }
                    }
                }

                Spacer()

                // BOTTOM SCRUBBER + 5-ACTION BAR (Ảnh #2)
                VStack(spacing: 14) {
                    // Thanh tua đỏ + thời gian còn lại
                    HStack(spacing: 12) {
                        GeometryReader { geo in
                            let ratio = duration > 0 ? min(1, max(0, currentTime / duration)) : 0
                            ZStack(alignment: .leading) {
                                Capsule()
                                    .fill(Color.white.opacity(0.32))
                                    .frame(height: 4)
                                Capsule()
                                    .fill(Color.lcRed)
                                    .frame(width: geo.size.width * ratio, height: 4)
                                Circle()
                                    .fill(Color.lcRed)
                                    .frame(width: 16, height: 16)
                                    .offset(x: max(0, geo.size.width * ratio - 8))
                            }
                            .frame(height: 24)
                            .contentShape(Rectangle())
                            .gesture(
                                DragGesture(minimumDistance: 0)
                                    .onChanged { value in
                                        isScrubbing = true
                                        let pct = min(1, max(0, Double(value.location.x / max(1, geo.size.width))))
                                        currentTime = pct * duration
                                    }
                                    .onEnded { value in
                                        let pct = min(1, max(0, Double(value.location.x / max(1, geo.size.width))))
                                        let target = pct * duration
                                        player.seek(to: CMTime(seconds: target, preferredTimescale: 600)) { _ in
                                            isScrubbing = false
                                        }
                                    }
                            )
                        }
                        .frame(height: 24)

                        Text(formatTime(max(0, duration - currentTime)))
                            .font(.caption.monospacedDigit())
                            .foregroundColor(.white)
                            .frame(minWidth: 44, alignment: .trailing)
                    }

                    // 5 nút chức năng dưới cùng nằm trong thanh Liquid Glass nổi
                    HStack(spacing: 14) {
                        bottomAction(icon: "scissors", label: l10n.saveClip) {
                            if let m = currentMovie {
                                if !store.isInList(m) { store.toggleList(m) }
                                showToast(store.language == .vi ? "Đã lưu vào Danh sách" : "Saved to My List")
                            }
                        }

                        bottomAction(icon: "speedometer", label: "\(l10n.speed) (\(formatRate(playbackRate)))") {
                            cycleSpeed()
                        }

                        if let movie = currentMovie, movie.type == .series {
                            bottomAction(icon: "rectangle.stack", label: l10n.episodes) {
                                showEpisodesSheet = true
                            }
                        }

                        bottomAction(icon: "captions.bubble", label: l10n.audioSubtitles) {
                            showAudioSubsSheet = true
                        }

                        if let next = nextRequest {
                            bottomAction(icon: "forward.end", label: l10n.nextEpisode) {
                                switchTo(next)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .liquidGlassCapsule(tint: .white, tintOpacity: 0.10, darkBackdrop: 0.34, shadowRadius: 12)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
            }
        }
    }

    private func lockedOverlay(_ l10n: L10n) -> some View {
        VStack {
            Spacer()
            Button {
                withAnimation { isLocked = false }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "lock.fill")
                    Text("\(l10n.screenLocked) • \(l10n.tapToUnlock)")
                        .font(.subheadline.bold())
                }
                .foregroundColor(.black)
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
                .background(Color.white)
                .clipShape(Capsule())
            }
            .padding(.bottom, 32)
        }
    }

    private func ratingCircle(icon: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: active ? "\(icon).fill" : icon)
                .font(.system(size: 16))
                .foregroundColor(active ? .lcRed : .white)
                .liquidGlassCircle(size: 38, tint: active ? .lcRed : .white, tintOpacity: active ? 0.22 : 0.12, darkBackdrop: 0.32)
        }
        .buttonStyle(LiquidGlassPressStyle())
    }

    private func bottomAction(icon: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 15))
                Text(label)
                    .font(.system(size: 13, weight: .semibold))
                    .lineLimit(1)
            }
            .foregroundColor(.white)
        }
        .buttonStyle(.plain)
    }

    // MARK: - In-Player Sheets

    private func episodesPickerSheet(_ l10n: L10n) -> some View {
        NavigationStack {
            List {
                if let movie = currentMovie {
                    ForEach(movie.sortedEpisodes) { ep in
                        Button {
                            if let url = ep.videoURL {
                                showEpisodesSheet = false
                                switchTo(PlaybackRequest(
                                    movieId: movie.id,
                                    movieTitle: movie.title,
                                    episode: ep,
                                    streamURL: url,
                                    totalDurationMinutes: ep.durationMinutes
                                ))
                            }
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text("\(ep.shortCode) — \(ep.title)")
                                        .font(.headline)
                                        .foregroundColor(ep.id == currentRequest.episode?.id ? .lcRed : .white)
                                    Text(ep.duration)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                                if ep.id == currentRequest.episode?.id {
                                    Image(systemName: "waveform")
                                        .foregroundColor(.lcRed)
                                }
                            }
                        }
                        .listRowBackground(Color.lcSurface)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.lcBackground.ignoresSafeArea())
            .navigationTitle(l10n.episodes)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(l10n.close) { showEpisodesSheet = false }
                }
            }
        }
    }

    private func audioSubtitleSheet(_ l10n: L10n) -> some View {
        let item = player.currentItem
        let audioGroup = item?.asset.mediaSelectionGroup(forMediaCharacteristic: .audible)
        let subGroup = item?.asset.mediaSelectionGroup(forMediaCharacteristic: .legible)

        return NavigationStack {
            List {
                Section(l10n.audioTrack) {
                    if let group = audioGroup, !group.options.isEmpty {
                        ForEach(group.options, id: \.displayName) { option in
                            Button {
                                item?.select(option, in: group)
                                showAudioSubsSheet = false
                            } label: {
                                HStack {
                                    Text(option.displayName).foregroundColor(.white)
                                    Spacer()
                                    if item?.currentMediaSelection.selectedMediaOption(in: group) == option {
                                        Image(systemName: "checkmark").foregroundColor(.lcRed)
                                    }
                                }
                            }
                            .listRowBackground(Color.lcSurface)
                        }
                    } else {
                        Text(l10n.originalDefault)
                            .foregroundColor(.secondary)
                            .listRowBackground(Color.lcSurface)
                    }
                }

                Section(l10n.subtitleTrack) {
                    if let group = subGroup, !group.options.isEmpty {
                        Button {
                            item?.select(nil, in: group)
                            showAudioSubsSheet = false
                        } label: {
                            HStack {
                                Text(l10n.off).foregroundColor(.white)
                                Spacer()
                                if item?.currentMediaSelection.selectedMediaOption(in: group) == nil {
                                    Image(systemName: "checkmark").foregroundColor(.lcRed)
                                }
                            }
                        }
                        .listRowBackground(Color.lcSurface)

                        ForEach(group.options, id: \.displayName) { option in
                            Button {
                                item?.select(option, in: group)
                                showAudioSubsSheet = false
                            } label: {
                                HStack {
                                    Text(option.displayName).foregroundColor(.white)
                                    Spacer()
                                    if item?.currentMediaSelection.selectedMediaOption(in: group) == option {
                                        Image(systemName: "checkmark").foregroundColor(.lcRed)
                                    }
                                }
                            }
                            .listRowBackground(Color.lcSurface)
                        }
                    } else {
                        Text(l10n.off)
                            .foregroundColor(.secondary)
                            .listRowBackground(Color.lcSurface)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.lcBackground.ignoresSafeArea())
            .navigationTitle(l10n.audioSubtitles)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(l10n.close) { showAudioSubsSheet = false }
                }
            }
        }
    }

    // MARK: - AVPlayer Logic

    private func loadStream(for request: PlaybackRequest) {
        try? AVAudioSession.sharedInstance().setCategory(.playback)
        let item = AVPlayerItem(url: request.streamURL)
        player.replaceCurrentItem(with: item)

        let saved = store.progress(forKey: request.progressKey)
        if saved > 1 {
            player.seek(to: CMTime(seconds: saved, preferredTimescale: 600))
        }
        player.play()
        player.rate = playbackRate
        isPlaying = true

        if let obs = timeObserver {
            player.removeTimeObserver(obs)
        }
        timeObserver = player.addPeriodicTimeObserver(
            forInterval: CMTime(seconds: 0.5, preferredTimescale: 600),
            queue: .main
        ) { time in
            if !isScrubbing {
                let sec = time.seconds
                if sec.isFinite { currentTime = sec }
            }
            if let dur = player.currentItem?.duration.seconds, dur.isFinite, dur > 0 {
                duration = dur
            }
        }
    }

    private func switchTo(_ next: PlaybackRequest) {
        saveProgressOnly()
        currentRequest = next
        loadStream(for: next)
    }

    private func togglePlayPause() {
        if isPlaying {
            player.pause()
            isPlaying = false
        } else {
            player.play()
            player.rate = playbackRate
            isPlaying = true
        }
    }

    private func seekBy(_ delta: Double) {
        let target = max(0, min(duration > 1 ? duration : currentTime + delta, currentTime + delta))
        currentTime = target
        player.seek(to: CMTime(seconds: target, preferredTimescale: 600))
    }

    private func cycleSpeed() {
        if let idx = rates.firstIndex(of: playbackRate) {
            playbackRate = rates[(idx + 1) % rates.count]
        } else {
            playbackRate = 1.0
        }
        if isPlaying {
            player.rate = playbackRate
        }
        showToast("\(store.l10n.speed): \(formatRate(playbackRate))")
    }

    private func saveProgressOnly() {
        let sec = player.currentTime().seconds
        if sec.isFinite && sec > 1 {
            store.setProgress(forKey: currentRequest.progressKey, seconds: sec)
        }
    }

    private func saveProgressAndCleanup() {
        saveProgressOnly()
        player.pause()
        if let obs = timeObserver {
            player.removeTimeObserver(obs)
            timeObserver = nil
        }
    }

    private func showToast(_ text: String) {
        withAnimation { toastMessage = text }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
            withAnimation {
                if toastMessage == text { toastMessage = nil }
            }
        }
    }

    private func formatTime(_ seconds: Double) -> String {
        let total = max(0, Int(seconds))
        let h = total / 3600
        let m = (total % 3600) / 60
        let s = total % 60
        if h > 0 {
            return String(format: "%d:%02d:%02d", h, m, s)
        }
        return String(format: "%02d:%02d", m, s)
    }

    private func formatRate(_ rate: Float) -> String {
        if rate == floor(rate) {
            return "\(Int(rate))x"
        }
        return "\(rate)x"
    }
}
