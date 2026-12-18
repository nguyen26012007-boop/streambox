import SwiftUI

struct DetailView: View {
    let movieId: UUID
    @EnvironmentObject var store: Store
    @State private var playback: PlaybackRequest?
    @State private var showEditor = false

    private var movie: Movie? {
        store.movie(by: movieId)
    }

    private func similarMovies(for movie: Movie) -> [Movie] {
        store.movies.filter { $0.genre == movie.genre && $0.id != movie.id }
    }

    var body: some View {
        Group {
            if let movie {
                detailContent(for: movie)
            } else {
                VStack(spacing: 10) {
                    Image(systemName: "film")
                        .font(.largeTitle)
                        .foregroundColor(.secondary)
                    Text("Phim này đã bị xóa.")
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.sbBackground.ignoresSafeArea())
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if store.isAdmin, movie != nil {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showEditor = true
                    } label: {
                        Label("Sửa", systemImage: "pencil")
                    }
                    .tint(.sbRed)
                }
            }
        }
        .sheet(isPresented: $showEditor) {
            if let movie {
                MovieEditorView(existingMovie: movie)
            }
        }
        .fullScreenCover(item: $playback) { PlayerView(initialRequest: $0) }
    }

    private func detailContent(for movie: Movie) -> some View {
        let resumeReq = store.resumeRequest(for: movie)
        let similar = similarMovies(for: movie)

        return ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                ZStack {
                    LinearGradient(colors: movie.colors, startPoint: .top, endPoint: .bottom)
                    if let url = movie.posterURL {
                        AsyncImage(url: url) { phase in
                            if case .success(let image) = phase {
                                image
                                    .resizable()
                                    .scaledToFill()
                            }
                        }
                    }
                    Color.black.opacity(0.35)
                    Button {
                        if let req = resumeReq { playback = req }
                    } label: {
                        Image(systemName: "play.circle.fill")
                            .font(.system(size: 64))
                            .foregroundColor(.white.opacity(resumeReq == nil ? 0.35 : 0.92))
                    }
                    .disabled(resumeReq == nil)
                }
                .frame(height: 240)
                .clipped()

                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 8) {
                        Text(movie.type.shortBadge)
                            .font(.caption2.bold())
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(Color.sbRed)
                            .foregroundColor(.white)
                            .cornerRadius(4)
                        Text("\(String(movie.year))  •  \(movie.rating)  •  \(movie.infoSummary)  •  \(movie.genre)")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }

                    Text(movie.title)
                        .font(.title.bold())

                    Button {
                        if let req = resumeReq { playback = req }
                    } label: {
                        Label(playButtonLabel(for: movie, request: resumeReq), systemImage: "play.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(resumeReq == nil ? Color.gray : Color.white)
                            .foregroundColor(.black)
                            .cornerRadius(6)
                    }
                    .disabled(resumeReq == nil)

                    Text(movie.overview)
                        .font(.body)
                        .foregroundColor(.white.opacity(0.92))

                    HStack(spacing: 16) {
                        Button {
                            store.toggleList(movie)
                        } label: {
                            Label(
                                store.isInList(movie) ? "Đã trong danh sách" : "Thêm vào danh sách",
                                systemImage: store.isInList(movie) ? "checkmark" : "plus"
                            )
                        }
                        .tint(.sbRed)

                        if store.isAdmin {
                            Button {
                                showEditor = true
                            } label: {
                                Label(
                                    movie.type == .series ? "Sửa phim / Thêm tập" : "Chỉnh sửa phim",
                                    systemImage: "pencil"
                                )
                            }
                            .tint(.white)
                        }
                    }
                    .font(.subheadline.bold())
                }
                .padding(.horizontal)

                if movie.type == .series {
                    episodesSection(for: movie)
                }

                if !similar.isEmpty {
                    MovieRow(title: "Phim tương tự", movies: similar)
                }
            }
            .padding(.bottom, 28)
        }
        .background(Color.sbBackground.ignoresSafeArea())
    }

    private func playButtonLabel(for movie: Movie, request: PlaybackRequest?) -> String {
        guard let req = request else { return "Chưa có nguồn phát" }
        if let ep = req.episode {
            let watched = store.progress(for: movie, episode: ep) > 1
            return watched ? "Xem tiếp Tập \(ep.number)" : "Phát Tập \(ep.number)"
        }
        return store.progress(for: movie) > 1 ? "Xem tiếp" : "Phát"
    }

    private func episodesSection(for movie: Movie) -> some View {
        let eps = movie.sortedEpisodes
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Danh sách tập (\(eps.count))")
                    .font(.title3.bold())
                Spacer()
                if store.isAdmin {
                    Button("Quản lý tập") { showEditor = true }
                        .font(.caption.bold())
                        .foregroundColor(.sbRed)
                }
            }
            .padding(.horizontal)

            if eps.isEmpty {
                Text("Chưa có tập nào được đăng.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .padding(.horizontal)
            } else {
                VStack(spacing: 10) {
                    ForEach(eps) { ep in
                        let watchedSec = store.progress(for: movie, episode: ep)
                        Button {
                            if let url = ep.videoURL {
                                playback = PlaybackRequest(
                                    movieId: movie.id,
                                    movieTitle: movie.title,
                                    episode: ep,
                                    streamURL: url
                                )
                            }
                        } label: {
                            VStack(alignment: .leading, spacing: 8) {
                                HStack(spacing: 12) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 6)
                                            .fill(LinearGradient(colors: movie.colors, startPoint: .topLeading, endPoint: .bottomTrailing))
                                            .frame(width: 96, height: 56)
                                        Image(systemName: "play.fill")
                                            .foregroundColor(.white)
                                    }
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text("Tập \(ep.number). \(ep.title)")
                                            .font(.subheadline.bold())
                                            .foregroundColor(.white)
                                            .multilineTextAlignment(.leading)
                                        Text(ep.duration)
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                        if watchedSec > 1 {
                                            Text("Đã xem \(Int(watchedSec / 60)) phút \(Int(watchedSec) % 60) giây")
                                                .font(.caption2)
                                                .foregroundColor(.sbRed)
                                        }
                                    }
                                    Spacer()
                                    Image(systemName: "play.circle")
                                        .font(.title3)
                                        .foregroundColor(.white.opacity(0.85))
                                }

                                if !ep.overview.isEmpty {
                                    Text(ep.overview)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                        .multilineTextAlignment(.leading)
                                }
                            }
                            .padding(12)
                            .background(Color.sbSurface)
                            .cornerRadius(8)
                        }
                        .buttonStyle(.plain)
                        .disabled(ep.videoURL == nil)
                    }
                }
                .padding(.horizontal)
            }
        }
    }
}
