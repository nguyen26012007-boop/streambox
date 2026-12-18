import SwiftUI

struct PosterView: View {
    let movie: Movie
    var width: CGFloat = 120

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            LinearGradient(colors: movie.colors, startPoint: .topLeading, endPoint: .bottomTrailing)
            Text(movie.title)
                .font(.caption.bold())
                .foregroundColor(.white)
                .multilineTextAlignment(.leading)
                .padding(8)
        }
        .frame(width: width, height: width * 1.5)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

struct MovieRow: View {
    let title: String
    let movies: [Movie]
    @EnvironmentObject var store: Store

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.title3.bold()).padding(.horizontal)
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 10) {
                    ForEach(movies) { movie in
                        NavigationLink(value: movie) {
                            VStack(alignment: .leading, spacing: 4) {
                                PosterView(movie: movie)
                                if let t = store.progress[movie.id], t > 1 {
                                    Capsule().fill(Color.sbRed).frame(width: 120, height: 3)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal)
            }
        }
    }
}
