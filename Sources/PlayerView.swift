import SwiftUI
import AVKit
import AVFoundation

struct PlayerView: View {
    let movie: Movie
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    @State private var player: AVPlayer?

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.black.ignoresSafeArea()
            if let player {
                VideoPlayer(player: player).ignoresSafeArea()
            }
            Button { dismiss() } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.title)
                    .foregroundColor(.white.opacity(0.85))
                    .padding()
            }
        }
        .onAppear {
            try? AVAudioSession.sharedInstance().setCategory(.playback)
            let p = AVPlayer(url: movie.streamURL)
            if let t = store.progress[movie.id], t > 1 {
                p.seek(to: CMTime(seconds: t, preferredTimescale: 600))
            }
            p.play()
            player = p
        }
        .onDisappear {
            if let p = player {
                let s = p.currentTime().seconds
                if s.isFinite { store.setProgress(movie.id, s) }
                p.pause()
            }
        }
    }
}
