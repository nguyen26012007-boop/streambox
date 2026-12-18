import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: Store
    @State private var playing: Movie?
    private let movies = MockData.movies

    private var genres: [String] {
        var seen = Set<String>()
        return movies.map(\.genre).filter { seen.insert($0).inserted }
    }

    private var continueWatching: [Movie] {
        movies.filter { (store.progress[$0.id] ?? 0) > 1 }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                if let hero = movies.first { heroView(hero) }
                if !continueWatching.isEmpty {
                    MovieRow(title: "Tiếp tục xem", movies: continueWatching)
                }
                MovieRow(title: "Thịnh hành", movies: movies)
                ForEach(genres, id: \.self) { genre in
                    MovieRow(title: genre, movies: movies.filter { $0.genre == genre })
                }
            }
            .padding(.bottom, 24)
        }
        .background(Color.sbBackground.ignoresSafeArea())
        .navigationTitle("StreamBox")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(for: Movie.self) { DetailView(movie: $0) }
        .fullScreenCover(item: $playing) { PlayerView(movie: $0) }
    }

    private func heroView(_ movie: Movie) -> some View {
        ZStack(alignment: .bottom) {
            LinearGradient(colors: movie.colors, startPoint: .top, endPoint: .bottom)
            VStack(spacing: 12) {
                Text(movie.title).font(.largeTitle.bold()).foregroundColor(.white)
                Text(movie.genre + " • " + String(movie.year)).font(.subheadline).foregroundColor(.white.opacity(0.8))
                HStack(spacing: 12) {
                    Button { playing = movie } label: {
                        Label("Phát", systemImage: "play.fill")
                            .frame(maxWidth: .infinity).padding(.vertical, 10)
                            .background(Color.white).foregroundColor(.black).cornerRadius(6)
                    }
                    Button { store.toggleList(movie) } label: {
                        Label(store.isInList(movie) ? "Đã thêm" : "Danh sách",
                              systemImage: store.isInList(movie) ? "checkmark" : "plus")
                            .frame(maxWidth: .infinity).padding(.vertical, 10)
                            .background(Color.white.opacity(0.25)).foregroundColor(.white).cornerRadius(6)
                    }
                }
                .padding(.horizontal)
            }
            .padding(.vertical, 24)
        }
        .frame(height: 360)
    }
}
