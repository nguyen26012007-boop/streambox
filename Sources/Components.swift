import SwiftUI

struct PosterView: View {
    let movie: Movie
    var width: CGFloat = 120
    var showBadge: Bool = true

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            LinearGradient(colors: movie.colors, startPoint: .topLeading, endPoint: .bottomTrailing)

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
                colors: [.clear, .black.opacity(0.75)],
                startPoint: .center,
                endPoint: .bottom
            )

            VStack(alignment: .leading, spacing: 4) {
                if showBadge {
                    HStack {
                        Text(movie.type == .series ? "BỘ • \(movie.episodes.count) TẬP" : "PHIM DÀI")
                            .font(.system(size: 9, weight: .bold))
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .background(Color.black.opacity(0.65))
                            .foregroundColor(.white)
                            .cornerRadius(4)
                        Spacer()
                    }
                    Spacer()
                }
                Text(movie.title)
                    .font(.caption.bold())
                    .foregroundColor(.white)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
            }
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
            Text(title)
                .font(.title3.bold())
                .padding(.horizontal)
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 10) {
                    ForEach(movies) { movie in
                        NavigationLink(value: movie.id) {
                            VStack(alignment: .leading, spacing: 4) {
                                PosterView(movie: movie)
                                if store.hasStarted(movie) {
                                    Capsule()
                                        .fill(Color.sbRed)
                                        .frame(width: 120, height: 3)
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
