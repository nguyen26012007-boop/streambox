import SwiftUI
import AVFoundation

/// Tổng hợp âm thanh mở đầu phong cách điện ảnh "TA-DUM" nhẹ nhàng trong bộ nhớ (không cần file mp3 rời).
private final class IntroSoundPlayer {
    static let shared = IntroSoundPlayer()
    private var audioPlayer: AVAudioPlayer?

    func playTaDum() {
        DispatchQueue.global(qos: .userInitiated).async {
            guard let wavData = Self.generateTaDumWAV() else { return }
            DispatchQueue.main.async {
                do {
                    try AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
                    try AVAudioSession.sharedInstance().setActive(true)
                    let player = try AVAudioPlayer(data: wavData)
                    player.volume = 0.85
                    player.prepareToPlay()
                    player.play()
                    self.audioPlayer = player
                } catch {
                    // Bỏ qua nếu thiết bị đang tắt tiếng / bận audio session
                }
            }
        }
    }

    func stop() {
        audioPlayer?.stop()
        audioPlayer = nil
    }

    private static func generateTaDumWAV() -> Data? {
        let sampleRate: Double = 44100
        let duration: Double = 2.4
        let sampleCount = Int(sampleRate * duration)
        var pcm = [Int16](repeating: 0, count: sampleCount)

        for i in 0..<sampleCount {
            let t = Double(i) / sampleRate
            var sample: Double = 0

            // Nhịp 1 "TA" (0.12s): trống trầm điện ảnh
            if t >= 0.12 {
                let dt = t - 0.12
                let env = exp(-dt * 11.0) * min(1.0, dt * 160.0)
                let freq = 92.0 * exp(-dt * 2.2) + 52.0
                sample += sin(2.0 * .pi * freq * dt) * env * 0.58
                sample += sin(2.0 * .pi * (freq * 2.0) * dt) * env * 0.18
            }

            // Nhịp 2 "DUM" (0.38s): cú nhấn bass sâu + hợp âm cinema ngân vang
            if t >= 0.38 {
                let dt = t - 0.38
                let punchEnv = exp(-dt * 6.5) * min(1.0, dt * 140.0)
                let bassFreq = 73.42 * exp(-dt * 1.1) + 46.25 // ~D2
                sample += sin(2.0 * .pi * bassFreq * dt) * punchEnv * 0.72

                // Hợp âm cinema D minor/fifth ấm (D3, A3, D4, F#4 shimmer)
                let padEnv = min(1.0, dt * 4.5) * exp(-dt * 1.45)
                sample += sin(2.0 * .pi * 146.83 * dt) * padEnv * 0.22
                sample += sin(2.0 * .pi * 220.00 * dt) * padEnv * 0.16
                sample += sin(2.0 * .pi * 293.66 * dt) * padEnv * 0.11
                sample += sin(2.0 * .pi * 440.00 * dt) * padEnv * 0.05
            }

            // Fade out mượt cuối clip
            if t > 2.05 {
                sample *= max(0, (duration - t) / 0.35)
            }

            let clamped = max(-0.95, min(0.95, sample))
            pcm[i] = Int16(clamped * Double(Int16.max))
        }

        return encodeWAV(pcm: pcm, sampleRate: Int(sampleRate))
    }

    private static func encodeWAV(pcm: [Int16], sampleRate: Int) -> Data {
        let numChannels: UInt16 = 1
        let bitsPerSample: UInt16 = 16
        let dataSize = UInt32(pcm.count * MemoryLayout<Int16>.size)
        let byteRate = UInt32(sampleRate) * UInt32(numChannels) * UInt32(bitsPerSample / 8)
        let blockAlign = numChannels * (bitsPerSample / 8)
        let chunkSize = 36 + dataSize

        var data = Data()
        data.append(contentsOf: [0x52, 0x49, 0x46, 0x46]) // "RIFF"
        var cs = chunkSize.littleEndian
        data.append(Data(bytes: &cs, count: 4))
        data.append(contentsOf: [0x57, 0x41, 0x56, 0x45]) // "WAVE"
        data.append(contentsOf: [0x66, 0x6D, 0x74, 0x20]) // "fmt "
        let subchunk1: UInt32 = 16
        var sc1 = subchunk1.littleEndian
        data.append(Data(bytes: &sc1, count: 4))
        let audioFmt: UInt16 = 1
        var af = audioFmt.littleEndian
        data.append(Data(bytes: &af, count: 2))
        var ch = numChannels.littleEndian
        data.append(Data(bytes: &ch, count: 2))
        var sr = UInt32(sampleRate).littleEndian
        data.append(Data(bytes: &sr, count: 4))
        var br = byteRate.littleEndian
        data.append(Data(bytes: &br, count: 4))
        var ba = blockAlign.littleEndian
        data.append(Data(bytes: &ba, count: 2))
        var bps = bitsPerSample.littleEndian
        data.append(Data(bytes: &bps, count: 2))
        data.append(contentsOf: [0x64, 0x61, 0x74, 0x61]) // "data"
        var ds = dataSize.littleEndian
        data.append(Data(bytes: &ds, count: 4))
        pcm.withUnsafeBufferPointer { ptr in
            data.append(UnsafeBufferPointer(start: ptr.baseAddress, count: ptr.count))
        }
        return data
    }
}

/// Video / màn hình Intro mở đầu chuẩn phong cách Netflix dành riêng cho ứng dụng LyCute.
/// Hỗ trợ phát file `lycute_intro.mp4` nếu có trong bundle, mặc định chạy intro điện ảnh 60/120fps kèm âm thanh "TA-DUM".
struct IntroSplashView: View {
    let onFinish: () -> Void

    @State private var startDate: Date = Date()
    @State private var finished = false
    @State private var showSkip = false
    @State private var videoPlayer: AVPlayer?
    @State private var hasBundledVideo = false

    private let totalDuration: Double = 2.95

    private let ribbonPalette: [Color] = [
        Color(hex: "E50914"),
        Color(hex: "FF2A4B"),
        Color(hex: "B20710"),
        Color(hex: "FF6B00"),
        Color(hex: "E50914"),
        Color(hex: "00C2FF"),
        Color(hex: "7B2FFF"),
        Color(hex: "FF1744"),
        Color(hex: "FFD000"),
        Color(hex: "E50914")
    ]

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if hasBundledVideo, let player = videoPlayer {
                VideoSurfaceView(player: player, videoGravity: .resizeAspectFill)
                    .ignoresSafeArea()
            } else {
                TimelineView(.animation) { timeline in
                    let elapsed = timeline.date.timeIntervalSince(startDate)
                    cinemaIntroCanvas(elapsed: elapsed)
                }
            }

            if showSkip {
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button {
                            completeIntro()
                        } label: {
                            HStack(spacing: 4) {
                                Text("Bỏ qua")
                                    .font(.lcSemiBold(12.5))
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 11, weight: .bold))
                            }
                            .foregroundColor(.white.opacity(0.88))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(Color.white.opacity(0.12))
                            .overlay(
                                Capsule().stroke(Color.white.opacity(0.24), lineWidth: 1)
                            )
                            .clipShape(Capsule())
                            .contentShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        .padding(.trailing, 20)
                        .padding(.bottom, 34)
                    }
                }
                .transition(.opacity)
            }
        }
        .statusBarHidden(true)
        .onAppear {
            startDate = Date()
            if let url = Bundle.main.url(forResource: "lycute_intro", withExtension: "mp4") {
                hasBundledVideo = true
                let item = AVPlayerItem(url: url)
                let p = AVPlayer(playerItem: item)
                videoPlayer = p
                NotificationCenter.default.addObserver(
                    forName: .AVPlayerItemDidPlayToEndTime,
                    object: item,
                    queue: .main
                ) { _ in
                    completeIntro()
                }
                p.play()
            } else {
                IntroSoundPlayer.shared.playTaDum()
                DispatchQueue.main.asyncAfter(deadline: .now() + totalDuration) {
                    completeIntro()
                }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) {
                withAnimation(.easeIn(duration: 0.25)) {
                    showSkip = true
                }
            }
        }
        .onDisappear {
            videoPlayer?.pause()
            IntroSoundPlayer.shared.stop()
        }
    }

    @ViewBuilder
    private func cinemaIntroCanvas(elapsed: Double) -> some View {
        let t = max(0, min(elapsed, totalDuration))

        // Phase 1: Biểu tượng chữ L đỏ sáng nổi lên & phóng to (0.0 -> 1.15s)
        let emblemAppear = min(1.0, t / 0.45)
        let emblemZoom = t < 0.55 ? 0.85 + 0.22 * (t / 0.55) : 1.07 + pow((t - 0.55) / 0.72, 2.3) * 4.5
        let emblemOpacity: Double = {
            if t < 0.72 { return emblemAppear }
            if t < 1.20 { return max(0, 1.0 - (t - 0.72) / 0.48) }
            return 0
        }()

        // Phase 2: Dải tia sáng điện ảnh Netflix spectrum bùng nổ (0.62 -> 1.95s)
        let raysProgress = max(0, min(1, (t - 0.62) / 1.25))
        let raysOpacity: Double = {
            if t < 0.62 { return 0 }
            if t < 0.95 { return (t - 0.62) / 0.33 }
            if t < 1.55 { return 1.0 }
            if t < 2.05 { return max(0, 1.0 - (t - 1.55) / 0.50) }
            return 0
        }()

        // Phase 3: Logo chữ LYCUTE sắc nét hiện ra với ánh sáng quét ngang (1.28 -> 2.95s)
        let wordProgress = max(0, min(1, (t - 1.28) / 0.55))
        let wordOpacity: Double = {
            if t < 1.28 { return 0 }
            if t < 1.65 { return (t - 1.28) / 0.37 }
            if t < 2.55 { return 1.0 }
            return max(0, 1.0 - (t - 2.55) / 0.40)
        }()
        let wordScale = 0.88 + 0.12 * (1 - pow(1 - wordProgress, 3))
        let sweepProgress = max(0, min(1, (t - 1.55) / 0.85))

        ZStack {
            // Quầng sáng đỏ điện ảnh ở nền sau
            RadialGradient(
                colors: [
                    Color.lcRed.opacity(0.32 * max(emblemOpacity, wordOpacity)),
                    Color.lcRed.opacity(0.08 * raysOpacity),
                    Color.black
                ],
                center: .center,
                startRadius: 10,
                endRadius: 340
            )
            .ignoresSafeArea()

            // Dải tia sáng dọc đa sắc chuẩn Netflix Intro
            if raysOpacity > 0.01 {
                GeometryReader { geo in
                    let w = geo.size.width
                    let h = geo.size.height
                    let count = 26
                    ZStack {
                        ForEach(0..<count, id: \.self) { idx in
                            let norm = (Double(idx) / Double(count - 1)) * 2.0 - 1.0 // -1..1
                            let spread = w * 0.68 * (0.18 + 0.95 * raysProgress)
                            let xPos = w * 0.5 + CGFloat(norm) * spread
                            let barW = CGFloat(3 + (idx % 5) * 4) * CGFloat(0.6 + raysProgress * 1.1)
                            let color = ribbonPalette[idx % ribbonPalette.count]
                            Rectangle()
                                .fill(
                                    LinearGradient(
                                        colors: [.clear, color, color.opacity(0.95), .clear],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .frame(width: barW, height: h * 1.15)
                                .position(x: xPos, y: h * 0.5)
                                .blur(radius: CGFloat(1.5 + Double(idx % 3)))
                                .opacity(raysOpacity * (0.45 + 0.55 * (1.0 - abs(norm) * 0.65)))
                        }
                    }
                    .blendMode(.screen)
                }
                .ignoresSafeArea()
            }

            // Phase 1: Chữ L Ribbon 3D đỏ rực phóng thẳng về phía người xem
            if emblemOpacity > 0.01 {
                ZStack {
                    // Bóng glow đỏ
                    lyCuteRibbonL(size: 132)
                        .blur(radius: 22)
                        .opacity(0.65)

                    lyCuteRibbonL(size: 132)
                }
                .scaleEffect(emblemZoom)
                .opacity(emblemOpacity)
            }

            // Phase 3: Chữ LYCUTE chuẩn rạp phim kèm tia sáng quét ngang + phụ đề
            if wordOpacity > 0.01 {
                VStack(spacing: 12) {
                    ZStack {
                        Text("LYCUTE")
                            .font(.custom("Anton-Regular", size: 62))
                            .tracking(6)
                            .foregroundColor(Color.lcRed)
                            .shadow(color: Color.lcRed.opacity(0.65), radius: 26, y: 0)

                        // Ánh sáng trắng quét ngang qua chữ LYCUTE
                        Text("LYCUTE")
                            .font(.custom("Anton-Regular", size: 62))
                            .tracking(6)
                            .foregroundColor(.white)
                            .mask(
                                LinearGradient(
                                    stops: [
                                        .init(color: .clear, location: max(0, sweepProgress - 0.16)),
                                        .init(color: .white.opacity(0.85), location: sweepProgress),
                                        .init(color: .clear, location: min(1, sweepProgress + 0.16))
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                    }

                    // Vạch đỏ mảnh mở rộng dưới logo
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [.clear, Color.lcRed, Color.white.opacity(0.9), Color.lcRed, .clear],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: 150 * wordProgress, height: 2.5)

                    Text("CINEMA • ORIGINALS")
                        .font(.lcBold(10.5))
                        .tracking(4.5)
                        .foregroundColor(.white.opacity(0.75 * wordProgress))
                }
                .scaleEffect(wordScale)
                .opacity(wordOpacity)
            }
        }
    }

    /// Biểu tượng chữ "L" phong cách dải ruy-băng đỏ 3D giống chữ N của Netflix.
    private func lyCuteRibbonL(size: CGFloat) -> some View {
        let barW = size * 0.28
        let height = size
        let footW = size * 0.72
        let footH = size * 0.25

        return ZStack(alignment: .bottomLeading) {
            // Thanh ngang đáy (tối hơn chút tạo chiều sâu 3D)
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [Color(hex: "9B040C"), Color(hex: "E50914")],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: footW, height: footH)
                .shadow(color: .black.opacity(0.55), radius: 8, x: 4, y: 0)

            // Cột dọc chính nổi lên phía trước với ánh đỏ rực
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [Color(hex: "FF2430"), Color(hex: "E50914"), Color(hex: "B20710")],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: barW, height: height)
                .shadow(color: .black.opacity(0.65), radius: 10, x: 6, y: 0)
        }
        .frame(width: footW, height: height)
    }

    private func completeIntro() {
        guard !finished else { return }
        finished = true
        videoPlayer?.pause()
        IntroSoundPlayer.shared.stop()
        withAnimation(.easeOut(duration: 0.32)) {
            onFinish()
        }
    }
}
