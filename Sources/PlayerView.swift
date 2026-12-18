import SwiftUI
import AVKit
import AVFoundation

struct PlayerView: View {
    let initialRequest: PlaybackRequest

    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss

    @State private var currentRequest: PlaybackRequest
    @State private var player: AVPlayer?

    init(initialRequest: PlaybackRequest) {
        self.initialRequest = initialRequest
        _currentRequest = State(initialValue: initialRequest)
    }

    private var nextRequest: PlaybackRequest? {
        store.nextEpisodeRequest(after: currentRequest)
    }

    var body: some View {
        ZStack(alignment: .top) {
            Color.black.ignoresSafeArea()
            if let player {
                VideoPlayer(player: player)
                    .ignoresSafeArea()
            }

            HStack(spacing: 12) {
                Button {
                    saveProgressAndPause()
                    dismiss()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(.white.opacity(0.9))
                }

                Text(currentRequest.displayTitle)
                    .font(.subheadline.bold())
                    .foregroundColor(.white)
                    .lineLimit(1)

                Spacer()

                if let next = nextRequest {
                    Button {
                        switchTo(next)
                    } label: {
                        Label("Tập \(next.episode?.number ?? 0)", systemImage: "forward.end.fill")
                            .font(.caption.bold())
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color.sbRed)
                            .foregroundColor(.white)
                            .cornerRadius(6)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 8)
            .background(
                LinearGradient(colors: [.black.opacity(0.75), .clear], startPoint: .top, endPoint: .bottom)
            )
        }
        .onAppear {
            startPlayback(for: currentRequest)
        }
        .onDisappear {
            saveProgressAndPause()
        }
    }

    private func startPlayback(for request: PlaybackRequest) {
        try? AVAudioSession.sharedInstance().setCategory(.playback)
        let p = AVPlayer(url: request.streamURL)
        let saved = store.progress(forKey: request.progressKey)
        if saved > 1 {
            p.seek(to: CMTime(seconds: saved, preferredTimescale: 600))
        }
        p.play()
        player = p
    }

    private func switchTo(_ next: PlaybackRequest) {
        saveProgressAndPause()
        currentRequest = next
        startPlayback(for: next)
    }

    private func saveProgressAndPause() {
        if let p = player {
            let s = p.currentTime().seconds
            if s.isFinite {
                store.setProgress(forKey: currentRequest.progressKey, seconds: s)
            }
            p.pause()
        }
    }
}
