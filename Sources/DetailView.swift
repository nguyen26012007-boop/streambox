import SwiftUI

struct DetailView: View {
    let movie: Movie
    @EnvironmentObject var store: Store
    @State private var playing: Movie?

    private var similar: [Movie] {
        MockData.movies.filter { $0.genre == movie.genre && $0.id != movie.id }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                ZStack {
                    LinearGradient(colors: movie.colors, startPoint: .top, endPoint: .bottom)
                    Button { playing = movie } label: {
                        Image(systemName: "play.circle.fill")
                            .font(.system(size: 64)).foregroundColor(.white.opacity(0.9))
                    }
                }
                .frame(height: 240)

                VStack(alignment: .leading, spacing: 10) {
                    Text(movie.title).font(.title.bold())
                    Text("\(String(movie.year))  •  \(movie.rating)  •  \(movie.duration)  •  \(movie.genre)")
                        .font(.subheadline).foregroundColor(.secondary)

                    Button { playing = movie } label: {
                        Label((store.progress[movie.id] ?? 0) > 1 ? "Xem tiếp" : "Phát", systemImage: "play.fill")
                            .frame(maxWidth: .infinity).padding(.vertical, 12)
                            .background(Color.white).foregroundColor(.black).cornerRadius(6)
                    }

                    Text(movie.overview).font(.body)

                    Button { store.toggleList(movie) } label: {
                        Label(store.isInList(movie) ? "Đã trong danh sách" : "Thêm vào danh sách",
                              systemImage: store.isInList(movie) ? "checkmark" : "plus")
                    }
                    .tint(.sbRed)
                }
                .padding(.horizontal)

                if !similar.isEmpty { MovieRow(title: "Phim tương tự", movies: similar) }
            }
        }
        .background(Color.sbBackground.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(item: $playing) { PlayerView(movie: $0) }
    }
}
