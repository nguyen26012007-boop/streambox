import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: Store
    @State private var playback: PlaybackRequest?

    private var genres: [String] {
        var seen = Set<String>()
        return store.movies.map(\.genre).filter { seen.insert($0).inserted }
    }

    private var continueWatching: [Movie] {
        store.movies.filter { store.hasStarted($0) }
    }

    private var seriesMovies: [Movie] {
        store.movies.filter { $0.type == .series }
    }

    private var singleMovies: [Movie] {
        store.movies.filter { $0.type == .single }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                if let hero = store.movies.first {
                    heroView(hero)
                } else {
                    VStack(spacing: 12) {
                        Image(systemName: "film.stack")
                            .font(.largeTitle)
                            .foregroundColor(.secondary)
                        Text("Chưa có phim nào")
                            .font(.headline)
                        if store.isAdmin {
                            Text("Vào tab Quản trị để đăng phim mới.")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 80)
                }

                if !continueWatching.isEmpty {
                    MovieRow(title: "Tiếp tục xem", movies: continueWatching)
                }
                if !store.movies.isEmpty {
                    MovieRow(title: "Mới cập nhật", movies: store.movies)
                }
                if !seriesMovies.isEmpty {
                    MovieRow(title: "Phim bộ nhiều tập", movies: seriesMovies)
                }
                if !singleMovies.isEmpty {
                    MovieRow(title: "Phim dài", movies: singleMovies)
                }
                ForEach(genres, id: \.self) { genre in
                    MovieRow(title: genre, movies: store.movies.filter { $0.genre == genre })
                }
            }
            .padding(.bottom, 24)
        }
        .background(Color.sbBackground.ignoresSafeArea())
        .navigationTitle("StreamBox")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(for: UUID.self) { DetailView(movieId: $0) }
        .fullScreenCover(item: $playback) { PlayerView(initialRequest: $0) }
    }

    private func heroView(_ movie: Movie) -> some View {
        ZStack(alignment: .bottom) {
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

            LinearGradient(
                colors: [.clear, Color.sbBackground.opacity(0.6), Color.sbBackground],
                startPoint: .top,
                endPoint: .bottom
            )

            VStack(spacing: 10) {
                Text(movie.type.shortBadge)
                    .font(.caption2.bold())
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color.sbRed)
                    .foregroundColor(.white)
                    .cornerRadius(4)

                Text(movie.title)
                    .font(.largeTitle.bold())
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                Text("\(movie.genre) • \(String(movie.year)) • \(movie.infoSummary)")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.85))

                HStack(spacing: 12) {
                    Button {
                        if let req = store.resumeRequest(for: movie) {
                            playback = req
                        }
                    } label: {
                        Label("Phát", systemImage: "play.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(Color.white)
                            .foregroundColor(.black)
                            .cornerRadius(6)
                    }
                    .disabled(store.resumeRequest(for: movie) == nil)

                    Button {
                        store.toggleList(movie)
                    } label: {
                        Label(
                            store.isInList(movie) ? "Đã thêm" : "Danh sách",
                            systemImage: store.isInList(movie) ? "checkmark" : "plus"
                        )
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(Color.white.opacity(0.25))
                        .foregroundColor(.white)
                        .cornerRadius(6)
                    }
                }
                .padding(.horizontal)
            }
            .padding(.vertical, 24)
        }
        .frame(height: 370)
        .clipped()
    }
}
