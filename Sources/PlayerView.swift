import SwiftUI
import AVKit
import AVFoundation
import UIKit

/// Lớp hiển thị AVPlayerLayer thuần không kèm nút mặc định của iOS để phủ trọn vẹn giao diện Netflix Player.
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

/// Trình phát video chuẩn Netflix iOS 100%:
/// - Trên cùng: X đóng + tiêu đề tập căn giữa + Cast / Phóng to màn hình
/// - Trái: Thanh trượt độ sáng dọc siêu mảnh 3.5pt kèm biểu tượng mặt trời trắng đơn sắc
/// - Giữa: Tua lùi 10s — Phát/Tạm dừng lớn — Tua tới 10s
/// - Dưới cùng: Thanh tua đỏ siêu mảnh 3pt + thời gian còn lại + đúng 1 hàng 5 nút gọn đều (Tốc độ, Khóa, Các tập, Âm thanh & P.đề, Tập tiếp theo)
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

    @State private var showSpeedBar = false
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
                withAnimation(.easeInOut(duration: 0.18)) {
                    if showSpeedBar {
                        showSpeedBar = false
                    } else {
                        showControls.toggle()
                    }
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
                        .font(.lcSemiBold(12.5))
                        .foregroundColor(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Color.black.opacity(0.85))
                        .cornerRadius(4)
                        .padding(.bottom, 96)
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

    // MARK: - Controls Overlay (100% Authentic Netflix iOS Player)

    private func controlsOverlay(_ l10n: L10n) -> some View {
        let currentRating = currentMovie.flatMap { store.rating(for: $0) }
        return ZStack {
            LinearGradient(
                stops: [
                    .init(color: .black.opacity(0.75), location: 0.0),
                    .init(color: .black.opacity(0.22), location: 0.35),
                    .init(color: .black.opacity(0.22), location: 0.65),
                    .init(color: .black.opacity(0.88), location: 1.0)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)

            VStack(spacing: 0) {
                // TOP BAR: Close + Centered Title + Cast / Aspect-Fill
                VStack(spacing: 14) {
                    ZStack {
                        Text(currentRequest.displayTitle)
                            .font(.lcSemiBold(14.5))
                            .foregroundColor(.white)
                            .lineLimit(1)
                            .padding(.horizontal, 78)

                        HStack {
                            Button {
                                saveProgressAndCleanup()
                                dismiss()
                            } label: {
                                Image(systemName: "xmark")
                                    .font(.system(size: 20, weight: .regular))
                                    .foregroundColor(.white)
                                    .frame(width: 36, height: 36)
                            }
                            .buttonStyle(.plain)

                            Spacer()

                            HStack(spacing: 16) {
                                Image(systemName: "airplayvideo")
                                    .font(.system(size: 18, weight: .regular))
                                    .foregroundColor(.white)

                                Button {
                                    fillScreen.toggle()
                                } label: {
                                    Image(systemName: fillScreen ? "arrow.down.right.and.arrow.up.left" : "arrow.up.left.and.arrow.down.right")
                                        .font(.system(size: 16, weight: .medium))
                                        .foregroundColor(.white)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    // 3 nút đánh giá đơn sắc tinh tế (không dùng màu vàng/emoji)
                    if let movie = currentMovie {
                        HStack(spacing: 12) {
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
                }
                .padding(.horizontal, 16)
                .padding(.top, 14)

                Spacer()

                // CENTER: Vertical Thin Brightness Bar (left) + Netflix -10 / Pause / +10
                ZStack {
                    HStack {
                        VStack(spacing: 10) {
                            GeometryReader { geo in
                                ZStack(alignment: .bottom) {
                                    Capsule()
                                        .fill(Color.white.opacity(0.28))
                                        .frame(width: 3.5)
                                    Capsule()
                                        .fill(Color.white)
                                        .frame(width: 3.5, height: geo.size.height * CGFloat(max(0.06, min(1, brightness))))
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
                            .frame(width: 28, height: 112)

                            Image(systemName: "sun.max")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(.white.opacity(0.9))
                        }
                        .padding(.leading, 14)
                        Spacer()
                    }

                    HStack(spacing: 52) {
                        Button { seekBy(-10) } label: {
                            Image(systemName: "gobackward.10")
                                .font(.system(size: 36, weight: .light))
                                .foregroundColor(.white)
                        }
                        .buttonStyle(.plain)

                        Button { togglePlayPause() } label: {
                            Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                                .font(.system(size: 46))
                                .foregroundColor(.white)
                                .frame(width: 56, height: 56)
                        }
                        .buttonStyle(.plain)

                        Button { seekBy(10) } label: {
                            Image(systemName: "goforward.10")
                                .font(.system(size: 36, weight: .light))
                                .foregroundColor(.white)
                        }
                        .buttonStyle(.plain)
                    }
                }

                Spacer()

                // OPTIONAL INLINE SPEED SELECTOR BAR
                if showSpeedBar {
                    HStack(spacing: 6) {
                        ForEach(rates, id: \.self) { r in
                            let selected = abs(playbackRate - r) < 0.01
                            Button {
                                playbackRate = r
                                if isPlaying { player.rate = r }
                                withAnimation { showSpeedBar = false }
                                showToast("\(l10n.speed): \(formatRate(r))")
                            } label: {
                                Text(formatRate(r))
                                    .font(.lcBold(12.5))
                                    .foregroundColor(selected ? .black : .white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 7)
                                    .background(selected ? Color.white : Color(hex: "262626"))
                                    .cornerRadius(4)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(6)
                    .background(Color(hex: "141414").opacity(0.95))
                    .cornerRadius(8)
                    .padding(.horizontal, 18)
                    .padding(.bottom, 10)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                }

                // BOTTOM SCRUBBER + SINGLE-ROW 5-ACTION BAR (Không bao giờ rớt dòng!)
                VStack(spacing: 14) {
                    // Thanh tua đỏ siêu mảnh 3pt + thời gian còn lại
                    HStack(spacing: 12) {
                        GeometryReader { geo in
                            let ratio = duration > 0 ? min(1, max(0, currentTime / duration)) : 0
                            ZStack(alignment: .leading) {
                                Capsule()
                                    .fill(Color.white.opacity(0.28))
                                    .frame(height: 3)
                                Capsule()
                                    .fill(Color.lcRed)
                                    .frame(width: geo.size.width * ratio, height: 3)
                                Circle()
                                    .fill(Color.lcRed)
                                    .frame(width: 13, height: 13)
                                    .offset(x: max(0, geo.size.width * ratio - 6.5))
                            }
                            .frame(height: 22)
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
                        .frame(height: 22)

                        Text(formatTime(max(0, duration - currentTime)))
                            .font(.system(size: 12, weight: .medium, design: .monospaced))
                            .foregroundColor(.white.opacity(0.92))
                            .frame(minWidth: 44, alignment: .trailing)
                    }

                    // 1 hàng ngang cân đối chuẩn Netflix iOS (Icon trên + nhãn gọn dưới)
                    HStack(spacing: 4) {
                        bottomStackedAction(icon: "gauge.with.dots.needle.67percent", label: "\(l10n.speed) (\(formatRate(playbackRate)))") {
                            withAnimation(.easeInOut(duration: 0.16)) {
                                showSpeedBar.toggle()
                            }
                        }

                        bottomStackedAction(icon: "lock", label: store.language == .vi ? "Khóa" : "Lock") {
                            withAnimation { isLocked = true }
                        }

                        if let movie = currentMovie, movie.type == .series {
                            bottomStackedAction(icon: "rectangle.stack", label: l10n.episodes) {
                                showEpisodesSheet = true
                            }
                        } else {
                            bottomStackedAction(icon: "bookmark", label: l10n.saveClip) {
                                if let m = currentMovie {
                                    if !store.isInList(m) { store.toggleList(m) }
                                    showToast(store.language == .vi ? "Đã lưu vào Danh sách" : "Saved to My List")
                                }
                            }
                        }

                        bottomStackedAction(
                            icon: "captions.bubble",
                            label: store.language == .vi ? "Phụ đề" : "Audio & Sub"
                        ) {
                            showAudioSubsSheet = true
                        }

                        if let next = nextRequest {
                            bottomStackedAction(icon: "forward.end", label: l10n.nextEpisode) {
                                switchTo(next)
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 18)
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
                        .font(.lcSemiBold(13.5))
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
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(active ? .white : .white.opacity(0.85))
                .frame(width: 34, height: 34)
                .background(active ? Color.lcRed : Color.white.opacity(0.10))
                .clipShape(Circle())
                .overlay(Circle().stroke(active ? Color.lcRed : Color.white.opacity(0.28), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private func bottomStackedAction(icon: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .regular))
                    .frame(height: 20)
                Text(label)
                    .font(.lcMedium(10.5))
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }
            .foregroundColor(.white.opacity(0.94))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 4)
            .contentShape(Rectangle())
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
                                        .font(.lcSemiBold(15))
                                        .foregroundColor(ep.id == currentRequest.episode?.id ? .lcRed : .white)
                                    Text(ep.duration)
                                        .font(.lcRegular(12))
                                        .foregroundColor(Color.lcMuted)
                                }
                                Spacer()
                                if ep.id == currentRequest.episode?.id {
                                    Image(systemName: "waveform")
                                        .foregroundColor(.lcRed)
                                }
                            }
                        }
                        .listRowBackground(Color.black)
                    }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background(Color.black.ignoresSafeArea())
            .navigationTitle(l10n.episodes)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(l10n.close) { showEpisodesSheet = false }
                        .foregroundColor(.white)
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
                            .listRowBackground(Color(hex: "141414"))
                        }
                    } else {
                        Text(l10n.originalDefault)
                            .foregroundColor(Color.lcMuted)
                            .listRowBackground(Color(hex: "141414"))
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
                        .listRowBackground(Color(hex: "141414"))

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
                            .listRowBackground(Color(hex: "141414"))
                        }
                    } else {
                        Text(l10n.off)
                            .foregroundColor(Color.lcMuted)
                            .listRowBackground(Color(hex: "141414"))
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.black.ignoresSafeArea())
            .navigationTitle(l10n.audioSubtitles)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(l10n.close) { showAudioSubsSheet = false }
                        .foregroundColor(.white)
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
