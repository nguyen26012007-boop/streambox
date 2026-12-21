import SwiftUI
import AVKit
import AVFoundation
import UIKit

/// Lớp hiển thị AVPlayerLayer thuần không kèm nút mặc định của iOS để phủ trọn vẹn giao diện Netflix Landscape Player.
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

/// Trình phát video xoay ngang tự động chuẩn Netflix iOS:
/// - Tự xoay ngang màn hình khi mở video, tự xoay dọc lại khi đóng.
/// - Nút X góc trên trái lớn 44x44 có vùng chạm tròn rõ ràng, nằm trong Safe Area không bị Dynamic Island hay gesture chặn.
/// - Thanh sáng dọc mảnh bên trái, nút Tua lùi 10s / Phát-Tạm dừng / Tua tới 10s ở giữa, chạm đúp 2 bên để tua nhanh 10s.
/// - Thanh tiến độ đỏ Netflix có giờ đã xem & còn lại, 1 hàng nút ngang gọn gàng, ngăn trượt bên phải cho Các tập & Phụ đề.
struct PlayerView: View {
    enum SideDrawer {
        case episodes
        case audioSubs
    }

    let initialRequest: PlaybackRequest

    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss

    @State private var currentRequest: PlaybackRequest
    @State private var player = AVPlayer()
    @State private var isPlaying = true
    @State private var isBuffering = true
    @State private var isMuted = false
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
    @State private var showRatingBar = false
    @State private var activeDrawer: SideDrawer?
    @State private var skipFeedback: String?
    @State private var skipFeedbackLeading = true
    @State private var swipeBackOffset: CGFloat = 0
    @State private var toastMessage: String?
    @State private var hideControlsWorkItem: DispatchWorkItem?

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
            // 1. Nền đen + Video tràn màn hình ngang
            Color.black.ignoresSafeArea()

            VideoSurfaceView(
                player: player,
                videoGravity: fillScreen ? .resizeAspectFill : .resizeAspect
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)

            // 2. Lớp bắt chạm nền (đặt SAU lớp điều khiển để KHÔNG BAO GIỜ cướp thao tác nút X hay nút chức năng!)
            HStack(spacing: 0) {
                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture(count: 2) {
                        guard !isLocked else { return }
                        seekBy(-10)
                        triggerSkipFeedback("-10s", leading: true)
                    }
                    .onTapGesture(count: 1) {
                        handleBackgroundTap()
                    }

                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture(count: 2) {
                        guard !isLocked else { return }
                        seekBy(10)
                        triggerSkipFeedback("+10s", leading: false)
                    }
                    .onTapGesture(count: 1) {
                        handleBackgroundTap()
                    }
            }
            .ignoresSafeArea()
            .zIndex(1)

            // 3. Hiệu ứng chạm đúp tua nhanh -10s / +10s
            if let feedback = skipFeedback {
                HStack {
                    if !skipFeedbackLeading { Spacer() }
                    VStack(spacing: 6) {
                        Image(systemName: skipFeedbackLeading ? "gobackward.10" : "goforward.10")
                            .font(.system(size: 28, weight: .semibold))
                        Text(feedback)
                            .font(.lcBold(13))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 22)
                    .padding(.vertical, 16)
                    .background(Color.black.opacity(0.68))
                    .clipShape(Capsule())
                    .padding(.horizontal, 64)
                    if skipFeedbackLeading { Spacer() }
                }
                .allowsHitTesting(false)
                .transition(.opacity.combined(with: .scale(scale: 0.9)))
                .zIndex(5)
            }

            // 4. Vòng xoay đang tải buffer
            if isBuffering && !showControls {
                ProgressView()
                    .tint(.lcRed)
                    .scaleEffect(1.3)
                    .allowsHitTesting(false)
                    .zIndex(6)
            }

            // 5. Giao diện điều khiển Netflix Landscape (tôn trọng Safe Area iPhone, đặt trên lớp nền)
            if showControls && activeDrawer == nil {
                if isLocked {
                    lockedOverlay(l10n)
                        .zIndex(10)
                } else {
                    controlsOverlay(l10n)
                        .zIndex(10)
                }
            }

            // 6. Ngăn trượt bên phải (Các tập / Âm thanh & Phụ đề) tối ưu cho màn hình ngang
            if let drawer = activeDrawer {
                sideDrawerContainer(drawer: drawer, l10n: l10n)
                    .transition(.move(edge: .trailing).combined(with: .opacity))
                    .zIndex(20)
            }

            // 7. Chỉ báo trực quan khi vuốt từ cạnh trái sang phải để thoát
            if swipeBackOffset > 8 {
                HStack {
                    HStack(spacing: 6) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .bold))
                        Text(store.language == .vi ? "Thoát" : "Exit")
                            .font(.lcBold(12.5))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(swipeBackOffset >= 80 ? Color.lcRed : Color.black.opacity(0.75))
                    .overlay(Capsule().stroke(Color.white.opacity(0.28), lineWidth: 1))
                    .clipShape(Capsule())
                    .padding(.leading, min(28, 10 + swipeBackOffset * 0.22))
                    Spacer()
                }
                .allowsHitTesting(false)
                .transition(.opacity)
                .zIndex(28)
            }

            // 8. Thông báo nhanh (Toast)
            if let toast = toastMessage {
                VStack {
                    Spacer()
                    Text(toast)
                        .font(.lcSemiBold(12.5))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.black.opacity(0.86))
                        .overlay(Capsule().stroke(Color.white.opacity(0.16), lineWidth: 1))
                        .clipShape(Capsule())
                        .padding(.bottom, 74)
                }
                .allowsHitTesting(false)
                .transition(.opacity)
                .zIndex(30)
            }
        }
        .offset(x: swipeBackOffset * 0.32)
        .simultaneousGesture(
            DragGesture(minimumDistance: 22, coordinateSpace: .local)
                .onChanged { value in
                    guard !isLocked, !isScrubbing else { return }
                    let startedNearLeft = value.startLocation.x < 110
                    let dx = value.translation.width
                    let dy = abs(value.translation.height)
                    guard startedNearLeft, dx > 0, dx > dy * 1.35 else {
                        if swipeBackOffset != 0 {
                            withAnimation(.easeOut(duration: 0.15)) { swipeBackOffset = 0 }
                        }
                        return
                    }
                    swipeBackOffset = min(140, dx)
                }
                .onEnded { value in
                    guard !isLocked, !isScrubbing else {
                        swipeBackOffset = 0
                        return
                    }
                    let startedNearLeft = value.startLocation.x < 110
                    let dx = value.translation.width
                    let dy = abs(value.translation.height)
                    let predicted = value.predictedEndTranslation.width
                    if startedNearLeft && dx > dy * 1.2 && (dx >= 78 || predicted >= 140) {
                        swipeBackOffset = 0
                        if activeDrawer != nil {
                            withAnimation(.easeOut(duration: 0.2)) { activeDrawer = nil }
                            scheduleAutoHideControls()
                        } else {
                            closePlayer()
                        }
                    } else {
                        withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                            swipeBackOffset = 0
                        }
                    }
                }
        )
        .statusBarHidden(true)
        .persistentSystemOverlays(.hidden)
        .onAppear {
            OrientationManager.enterLandscapePlayer()
            loadStream(for: currentRequest)
            scheduleAutoHideControls()
        }
        .onDisappear {
            hideControlsWorkItem?.cancel()
            saveProgressAndCleanup()
            OrientationManager.exitToPortrait()
        }
    }

    // MARK: - Controls Overlay (Netflix iOS Landscape UI)

    private func controlsOverlay(_ l10n: L10n) -> some View {
        let currentRating = currentMovie.flatMap { store.rating(for: $0) }
        return ZStack {
            // Lớp gradient làm nổi chữ & nút, không chặn thao tác chạm
            LinearGradient(
                stops: [
                    .init(color: .black.opacity(0.78), location: 0.0),
                    .init(color: .black.opacity(0.18), location: 0.28),
                    .init(color: .black.opacity(0.18), location: 0.70),
                    .init(color: .black.opacity(0.90), location: 1.0)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)

            VStack(spacing: 0) {
                // TOP BAR: Nút X đóng 44x44 dễ bấm tuyệt đối + Tiêu đề căn giữa + Âm thanh / Zoom / Cast
                HStack(spacing: 12) {
                    Button(action: closePlayer) {
                        Image(systemName: "xmark")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 44, height: 44)
                            .background(Color.black.opacity(0.52))
                            .overlay(Circle().stroke(Color.white.opacity(0.22), lineWidth: 1))
                            .clipShape(Circle())
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(l10n.close)

                    Spacer(minLength: 8)

                    VStack(spacing: 2) {
                        Text(currentRequest.displayTitle)
                            .font(.lcBold(15))
                            .foregroundColor(.white)
                            .lineLimit(1)

                        HStack(spacing: 6) {
                            Text("HD")
                                .font(.system(size: 9.5, weight: .heavy))
                                .padding(.horizontal, 4.5)
                                .padding(.vertical, 1)
                                .background(Color.white.opacity(0.18))
                                .cornerRadius(3)
                            if let genre = currentMovie?.genre, !genre.isEmpty {
                                Text(genre)
                                    .font(.lcMedium(11))
                                    .foregroundColor(.white.opacity(0.76))
                            }
                            if abs(playbackRate - 1.0) > 0.01 {
                                Text("• \(formatRate(playbackRate))")
                                    .font(.lcBold(11))
                                    .foregroundColor(.lcRed)
                            }
                        }
                        .foregroundColor(.white.opacity(0.9))
                    }

                    Spacer(minLength: 8)

                    HStack(spacing: 10) {
                        topIconButton(icon: isMuted ? "speaker.slash.fill" : "speaker.wave.2.fill") {
                            isMuted.toggle()
                            player.isMuted = isMuted
                            scheduleAutoHideControls()
                        }

                        topIconButton(icon: fillScreen ? "arrow.down.right.and.arrow.up.left" : "arrow.up.left.and.arrow.down.right") {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                fillScreen.toggle()
                            }
                            showToast(fillScreen
                                ? (store.language == .vi ? "Phóng đầy màn hình" : "Zoom to Fill")
                                : (store.language == .vi ? "Tỷ lệ gốc" : "Fit to Screen"))
                            scheduleAutoHideControls()
                        }

                        topIconButton(icon: "airplayvideo") {
                            showToast(store.language == .vi ? "Đang tìm thiết bị AirPlay..." : "Searching for AirPlay...")
                            scheduleAutoHideControls()
                        }
                    }
                }
                .padding(.top, 10)

                Spacer(minLength: 8)

                // CENTER AREA: Thanh độ sáng dọc mảnh bên trái + Nút điều khiển lớn ở giữa
                ZStack {
                    // Thanh chỉnh độ sáng dọc (bên trái, cách nút X an toàn)
                    HStack {
                        VStack(spacing: 8) {
                            GeometryReader { geo in
                                ZStack(alignment: .bottom) {
                                    Capsule()
                                        .fill(Color.white.opacity(0.24))
                                        .frame(width: 4)
                                    Capsule()
                                        .fill(Color.white)
                                        .frame(width: 4, height: geo.size.height * CGFloat(max(0.06, min(1, brightness))))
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
                                            scheduleAutoHideControls()
                                        }
                                )
                            }
                            .frame(width: 30, height: 110)

                            Image(systemName: "sun.max.fill")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(.white.opacity(0.9))
                        }
                        .padding(.vertical, 10)
                        .padding(.horizontal, 4)
                        .background(Color.black.opacity(0.32))
                        .clipShape(Capsule())

                        Spacer()
                    }

                    // 3 nút trung tâm: Tua lùi 10s — Phát/Tạm dừng — Tua tới 10s
                    HStack(spacing: 56) {
                        Button {
                            seekBy(-10)
                            scheduleAutoHideControls()
                        } label: {
                            Image(systemName: "gobackward.10")
                                .font(.system(size: 34, weight: .regular))
                                .foregroundColor(.white)
                                .frame(width: 56, height: 56)
                                .contentShape(Circle())
                        }
                        .buttonStyle(.plain)

                        Button {
                            togglePlayPause()
                            scheduleAutoHideControls()
                        } label: {
                            ZStack {
                                Circle()
                                    .fill(Color.black.opacity(0.45))
                                    .frame(width: 68, height: 68)
                                    .overlay(Circle().stroke(Color.white.opacity(0.25), lineWidth: 1.2))
                                if isBuffering {
                                    ProgressView()
                                        .tint(.white)
                                        .scaleEffect(1.15)
                                } else {
                                    Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                                        .font(.system(size: 30, weight: .bold))
                                        .foregroundColor(.white)
                                        .offset(x: isPlaying ? 0 : 2)
                                }
                            }
                            .contentShape(Circle())
                        }
                        .buttonStyle(.plain)

                        Button {
                            seekBy(10)
                            scheduleAutoHideControls()
                        } label: {
                            Image(systemName: "goforward.10")
                                .font(.system(size: 34, weight: .regular))
                                .foregroundColor(.white)
                                .frame(width: 56, height: 56)
                                .contentShape(Circle())
                        }
                        .buttonStyle(.plain)
                    }
                }

                Spacer(minLength: 8)

                // INLINE POPOVER: Chọn tốc độ phát hoặc Đánh giá phim (gọn đẹp không che màn hình)
                if showSpeedBar {
                    HStack(spacing: 6) {
                        ForEach(rates, id: \.self) { r in
                            let selected = abs(playbackRate - r) < 0.01
                            Button {
                                playbackRate = r
                                if isPlaying { player.rate = r }
                                withAnimation(.easeInOut(duration: 0.16)) { showSpeedBar = false }
                                showToast("\(l10n.speed): \(formatRate(r))")
                                scheduleAutoHideControls()
                            } label: {
                                Text(formatRate(r))
                                    .font(.lcBold(12.5))
                                    .foregroundColor(selected ? .black : .white)
                                    .frame(minWidth: 48)
                                    .padding(.vertical, 7)
                                    .background(selected ? Color.white : Color(hex: "262626"))
                                    .cornerRadius(6)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(6)
                    .background(Color(hex: "141414").opacity(0.95))
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.white.opacity(0.14), lineWidth: 1))
                    .cornerRadius(10)
                    .padding(.bottom, 10)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                } else if showRatingBar, let movie = currentMovie {
                    HStack(spacing: 14) {
                        ratingPill(icon: "hand.thumbsdown", label: store.language == .vi ? "Không hợp" : "Not for me", active: currentRating == .dislike) {
                            store.setRating(.dislike, for: movie)
                            withAnimation { showRatingBar = false }
                            showToast(store.language == .vi ? "Đã ghi nhận đánh giá" : "Rating saved")
                        }
                        ratingPill(icon: "hand.thumbsup", label: store.language == .vi ? "Thích" : "Like", active: currentRating == .like) {
                            store.setRating(.like, for: movie)
                            withAnimation { showRatingBar = false }
                            showToast(store.language == .vi ? "Đã thích phim này" : "Liked")
                        }
                        ratingPill(icon: "heart", label: store.language == .vi ? "Rất mê" : "Love", active: currentRating == .love) {
                            store.setRating(.love, for: movie)
                            withAnimation { showRatingBar = false }
                            showToast(store.language == .vi ? "Đã yêu thích phim này" : "Loved")
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color(hex: "141414").opacity(0.95))
                    .overlay(Capsule().stroke(Color.white.opacity(0.14), lineWidth: 1))
                    .clipShape(Capsule())
                    .padding(.bottom, 10)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                }

                // BOTTOM DOCK: Thanh tua đỏ Netflix (đã xem / còn lại) + Hàng nút điều khiển ngang thoáng mắt
                VStack(spacing: 10) {
                    HStack(spacing: 12) {
                        Text(formatTime(currentTime))
                            .font(.system(size: 11.5, weight: .semibold, design: .monospaced))
                            .foregroundColor(.white.opacity(0.9))
                            .frame(minWidth: 42, alignment: .leading)

                        GeometryReader { geo in
                            let ratio = duration > 0 ? min(1, max(0, currentTime / duration)) : 0
                            ZStack(alignment: .leading) {
                                Capsule()
                                    .fill(Color.white.opacity(0.28))
                                    .frame(height: isScrubbing ? 5 : 3.5)
                                Capsule()
                                    .fill(Color.lcRed)
                                    .frame(width: geo.size.width * ratio, height: isScrubbing ? 5 : 3.5)
                                Circle()
                                    .fill(Color.lcRed)
                                    .frame(width: isScrubbing ? 17 : 13, height: isScrubbing ? 17 : 13)
                                    .shadow(color: Color.lcRed.opacity(0.55), radius: 4)
                                    .offset(x: max(0, min(geo.size.width - 13, geo.size.width * ratio - (isScrubbing ? 8.5 : 6.5))))
                            }
                            .frame(height: 26)
                            .contentShape(Rectangle())
                            .gesture(
                                DragGesture(minimumDistance: 0)
                                    .onChanged { value in
                                        hideControlsWorkItem?.cancel()
                                        isScrubbing = true
                                        let pct = min(1, max(0, Double(value.location.x / max(1, geo.size.width))))
                                        currentTime = pct * duration
                                    }
                                    .onEnded { value in
                                        let pct = min(1, max(0, Double(value.location.x / max(1, geo.size.width))))
                                        let target = pct * duration
                                        player.seek(to: CMTime(seconds: target, preferredTimescale: 600)) { _ in
                                            isScrubbing = false
                                            scheduleAutoHideControls()
                                        }
                                    }
                            )
                        }
                        .frame(height: 26)

                        Text("-\(formatTime(max(0, duration - currentTime)))")
                            .font(.system(size: 11.5, weight: .semibold, design: .monospaced))
                            .foregroundColor(.white.opacity(0.85))
                            .frame(minWidth: 48, alignment: .trailing)
                    }

                    // 1 hàng nút ngang chuẩn Netflix Landscape
                    HStack(spacing: 8) {
                        landscapeActionButton(
                            icon: "gauge.with.dots.needle.67percent",
                            label: "\(l10n.speed) (\(formatRate(playbackRate)))",
                            isActive: showSpeedBar
                        ) {
                            withAnimation(.easeInOut(duration: 0.16)) {
                                showRatingBar = false
                                showSpeedBar.toggle()
                            }
                            scheduleAutoHideControls()
                        }

                        landscapeActionButton(
                            icon: "lock",
                            label: store.language == .vi ? "Khóa" : "Lock"
                        ) {
                            withAnimation {
                                showSpeedBar = false
                                showRatingBar = false
                                isLocked = true
                            }
                        }

                        if let movie = currentMovie, movie.type == .series {
                            landscapeActionButton(
                                icon: "rectangle.stack",
                                label: l10n.episodes
                            ) {
                                hideControlsWorkItem?.cancel()
                                withAnimation(.easeOut(duration: 0.22)) {
                                    activeDrawer = .episodes
                                }
                            }
                        } else if let m = currentMovie {
                            let saved = store.isInList(m)
                            landscapeActionButton(
                                icon: saved ? "checkmark" : "plus",
                                label: store.language == .vi ? (saved ? "Đã lưu" : "Danh sách") : (saved ? "Saved" : "My List"),
                                isActive: saved
                            ) {
                                store.toggleList(m)
                                showToast(store.isInList(m)
                                    ? (store.language == .vi ? "Đã thêm vào Danh sách" : "Added to My List")
                                    : (store.language == .vi ? "Đã gỡ khỏi Danh sách" : "Removed from My List"))
                                scheduleAutoHideControls()
                            }
                        }

                        landscapeActionButton(
                            icon: "captions.bubble",
                            label: store.language == .vi ? "Âm thanh & Phụ đề" : "Audio & Subtitles"
                        ) {
                            hideControlsWorkItem?.cancel()
                            withAnimation(.easeOut(duration: 0.22)) {
                                activeDrawer = .audioSubs
                            }
                        }

                        if currentMovie != nil {
                            landscapeActionButton(
                                icon: currentRating == .love ? "heart.fill" : (currentRating == .like ? "hand.thumbsup.fill" : "hand.thumbsup"),
                                label: l10n.rate,
                                isActive: showRatingBar || currentRating != nil
                            ) {
                                withAnimation(.easeInOut(duration: 0.16)) {
                                    showSpeedBar = false
                                    showRatingBar.toggle()
                                }
                                scheduleAutoHideControls()
                            }
                        }

                        if let next = nextRequest {
                            landscapeActionButton(
                                icon: "forward.end.fill",
                                label: l10n.nextEpisode
                            ) {
                                switchTo(next)
                            }
                        }
                    }
                }
                .padding(.bottom, 10)
            }
            .padding(.horizontal, 18)
        }
    }

    private func lockedOverlay(_ l10n: L10n) -> some View {
        VStack {
            Spacer()
            Button {
                withAnimation {
                    isLocked = false
                    scheduleAutoHideControls()
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "lock.open.fill")
                    Text("\(l10n.screenLocked) • \(l10n.tapToUnlock)")
                        .font(.lcSemiBold(13.5))
                }
                .foregroundColor(.black)
                .padding(.horizontal, 20)
                .padding(.vertical, 11)
                .background(Color.white)
                .clipShape(Capsule())
                .shadow(color: .black.opacity(0.45), radius: 10)
                .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .padding(.bottom, 24)
        }
    }

    // MARK: - Netflix Landscape Right-Side Drawers

    private func sideDrawerContainer(drawer: SideDrawer, l10n: L10n) -> some View {
        ZStack(alignment: .trailing) {
            Color.black.opacity(0.55)
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation(.easeOut(duration: 0.2)) { activeDrawer = nil }
                    scheduleAutoHideControls()
                }

            VStack(spacing: 0) {
                HStack {
                    Text(drawer == .episodes ? l10n.episodes : l10n.audioSubtitles)
                        .font(.lcBold(16))
                        .foregroundColor(.white)
                    Spacer()
                    Button {
                        withAnimation(.easeOut(duration: 0.2)) { activeDrawer = nil }
                        scheduleAutoHideControls()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 36, height: 36)
                            .background(Color.white.opacity(0.12))
                            .clipShape(Circle())
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 14)
                .overlay(alignment: .bottom) {
                    Rectangle().fill(Color.white.opacity(0.10)).frame(height: 1)
                }

                ScrollView(showsIndicators: false) {
                    if drawer == .episodes {
                        episodesDrawerList(l10n)
                    } else {
                        audioSubtitlesDrawerList(l10n)
                    }
                }
            }
            .frame(width: 320)
            .frame(maxHeight: .infinity)
            .background(Color(hex: "121212").opacity(0.97))
            .overlay(alignment: .leading) {
                Rectangle().fill(Color.white.opacity(0.12)).frame(width: 1)
            }
        }
    }

    private func episodesDrawerList(_ l10n: L10n) -> some View {
        VStack(spacing: 10) {
            if let movie = currentMovie {
                ForEach(movie.sortedEpisodes) { ep in
                    let isCurrent = ep.id == currentRequest.episode?.id
                    Button {
                        if let url = ep.videoURL {
                            withAnimation(.easeOut(duration: 0.2)) { activeDrawer = nil }
                            switchTo(PlaybackRequest(
                                movieId: movie.id,
                                movieTitle: movie.title,
                                episode: ep,
                                streamURL: url,
                                totalDurationMinutes: ep.durationMinutes
                            ))
                        }
                    } label: {
                        HStack(spacing: 12) {
                            Text(ep.shortCode)
                                .font(.lcBold(11))
                                .foregroundColor(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 5)
                                .background(isCurrent ? Color.lcRed : Color(hex: "2B2B2B"))
                                .cornerRadius(4)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(ep.title)
                                    .font(.lcSemiBold(13.5))
                                    .foregroundColor(isCurrent ? .lcRed : .white)
                                    .lineLimit(1)
                                Text(ep.duration)
                                    .font(.lcRegular(11.5))
                                    .foregroundColor(Color.lcMuted)
                            }

                            Spacer()

                            if isCurrent {
                                Image(systemName: "waveform")
                                    .foregroundColor(.lcRed)
                            }
                        }
                        .padding(10)
                        .background(isCurrent ? Color.white.opacity(0.08) : Color.white.opacity(0.03))
                        .cornerRadius(8)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(14)
    }

    private func audioSubtitlesDrawerList(_ l10n: L10n) -> some View {
        let item = player.currentItem
        let audioGroup = item?.asset.mediaSelectionGroup(forMediaCharacteristic: .audible)
        let subGroup = item?.asset.mediaSelectionGroup(forMediaCharacteristic: .legible)

        return VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 8) {
                Text(l10n.audioTrack.uppercased())
                    .font(.lcBold(11))
                    .tracking(1.1)
                    .foregroundColor(Color.lcMuted)

                if let group = audioGroup, !group.options.isEmpty {
                    ForEach(group.options, id: \.displayName) { option in
                        let selected = item?.currentMediaSelection.selectedMediaOption(in: group) == option
                        drawerOptionRow(title: option.displayName, selected: selected) {
                            item?.select(option, in: group)
                            withAnimation { activeDrawer = nil }
                        }
                    }
                } else {
                    drawerOptionRow(title: l10n.originalDefault, selected: true) {}
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text(l10n.subtitleTrack.uppercased())
                    .font(.lcBold(11))
                    .tracking(1.1)
                    .foregroundColor(Color.lcMuted)

                if let group = subGroup, !group.options.isEmpty {
                    let isOff = item?.currentMediaSelection.selectedMediaOption(in: group) == nil
                    drawerOptionRow(title: l10n.off, selected: isOff) {
                        item?.select(nil, in: group)
                        withAnimation { activeDrawer = nil }
                    }
                    ForEach(group.options, id: \.displayName) { option in
                        let selected = item?.currentMediaSelection.selectedMediaOption(in: group) == option
                        drawerOptionRow(title: option.displayName, selected: selected) {
                            item?.select(option, in: group)
                            withAnimation { activeDrawer = nil }
                        }
                    }
                } else {
                    drawerOptionRow(title: l10n.off, selected: true) {}
                }
            }
        }
        .padding(16)
    }

    private func drawerOptionRow(title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .font(selected ? .lcSemiBold(13.5) : .lcRegular(13.5))
                    .foregroundColor(selected ? .white : .white.opacity(0.72))
                Spacer()
                if selected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.lcRed)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(selected ? Color.white.opacity(0.10) : Color.white.opacity(0.03))
            .cornerRadius(8)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Small UI Helpers

    private func topIconButton(icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white)
                .frame(width: 40, height: 40)
                .background(Color.black.opacity(0.45))
                .overlay(Circle().stroke(Color.white.opacity(0.16), lineWidth: 1))
                .clipShape(Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
    }

    private func landscapeActionButton(
        icon: String,
        label: String,
        isActive: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .medium))
                Text(label)
                    .font(.lcSemiBold(12))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundColor(isActive ? .lcRed : .white.opacity(0.95))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .padding(.horizontal, 8)
            .background(isActive ? Color.lcRed.opacity(0.16) : Color.white.opacity(0.08))
            .cornerRadius(8)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func ratingPill(icon: String, label: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: active ? "\(icon).fill" : icon)
                    .font(.system(size: 14, weight: .semibold))
                Text(label)
                    .font(.lcSemiBold(12))
            }
            .foregroundColor(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(active ? Color.lcRed : Color.white.opacity(0.10))
            .clipShape(Capsule())
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Actions & AVPlayer Logic

    private func closePlayer() {
        hideControlsWorkItem?.cancel()
        saveProgressAndCleanup()
        OrientationManager.exitToPortrait()
        dismiss()
    }

    private func handleBackgroundTap() {
        withAnimation(.easeInOut(duration: 0.18)) {
            if activeDrawer != nil {
                activeDrawer = nil
            } else if showSpeedBar || showRatingBar {
                showSpeedBar = false
                showRatingBar = false
            } else {
                showControls.toggle()
            }
        }
        if showControls {
            scheduleAutoHideControls()
        }
    }

    private func scheduleAutoHideControls() {
        hideControlsWorkItem?.cancel()
        guard isPlaying && !isScrubbing && activeDrawer == nil else { return }
        let work = DispatchWorkItem {
            if isPlaying && !isScrubbing && !showSpeedBar && !showRatingBar && activeDrawer == nil {
                withAnimation(.easeOut(duration: 0.25)) {
                    showControls = false
                }
            }
        }
        hideControlsWorkItem = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 4.0, execute: work)
    }

    private func triggerSkipFeedback(_ text: String, leading: Bool) {
        skipFeedbackLeading = leading
        withAnimation(.easeOut(duration: 0.15)) {
            skipFeedback = text
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.75) {
            withAnimation(.easeOut(duration: 0.2)) {
                if skipFeedback == text { skipFeedback = nil }
            }
        }
    }

    private func loadStream(for request: PlaybackRequest) {
        try? AVAudioSession.sharedInstance().setCategory(.playback)
        try? AVAudioSession.sharedInstance().setActive(true)
        isBuffering = true

        let item = AVPlayerItem(url: request.streamURL)
        player.replaceCurrentItem(with: item)
        player.isMuted = isMuted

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
            forInterval: CMTime(seconds: 0.4, preferredTimescale: 600),
            queue: .main
        ) { time in
            isBuffering = (player.timeControlStatus == .waitingToPlayAtSpecifiedRate)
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
        scheduleAutoHideControls()
    }

    private func togglePlayPause() {
        if isPlaying {
            player.pause()
            isPlaying = false
            hideControlsWorkItem?.cancel()
        } else {
            player.play()
            player.rate = playbackRate
            isPlaying = true
            scheduleAutoHideControls()
        }
    }

    private func seekBy(_ delta: Double) {
        let maxDur = duration > 1 ? duration : currentTime + abs(delta)
        let target = max(0, min(maxDur, currentTime + delta))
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
