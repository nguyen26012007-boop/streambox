import SwiftUI

/// Tab Clip — danh sách đoạn giới thiệu ngắn toàn màn hình phong cách Netflix Clips.
struct ClipsView: View {
    @EnvironmentObject var store: Store
    let onSelectMovie: (Movie) -> Void
    let onPlayMovie: (Movie) -> Void

    var body: some View {
        let l10n = store.l10n
        ZStack {
            Color.lcBackground.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: 20) {
                    HStack {
                        LyCuteBrandIcon(icon: store.appIcon, size: 28)
                        Text(l10n.clips)
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                    ForEach(store.movies) { movie in
                        clipCard(movie, l10n: l10n)
                    }
                }
                .padding(.bottom, 108)
            }
        }
    }

    private func clipCard(_ movie: Movie, l10n: L10n) -> some View {
        ZStack(alignment: .bottom) {
            LinearGradient(colors: movie.colors, startPoint: .topLeading, endPoint: .bottomTrailing)

            if let url = movie.backdropURL {
                AsyncImage(url: url) { phase in
                    if case .success(let image) = phase {
                        image.resizable().scaledToFill()
                    }
                }
            }

            LinearGradient(
                colors: [.black.opacity(0.15), .clear, .black.opacity(0.92)],
                startPoint: .top,
                endPoint: .bottom
            )

            // Center Play
            Button {
                store.markTrailerWatched(movie)
                onPlayMovie(movie)
            } label: {
                Circle()
                    .fill(Color.black.opacity(0.5))
                    .frame(width: 64, height: 64)
                    .overlay(Circle().stroke(Color.white, lineWidth: 2))
                    .overlay(
                        Image(systemName: "play.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.white)
                            .offset(x: 2)
                    )
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            HStack(alignment: .bottom, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Text(movie.type == .series ? l10n.seriesBadge : l10n.singleBadge)
                            .font(.system(size: 10, weight: .black))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.lcRed)
                            .foregroundColor(.white)
                            .cornerRadius(3)
                        Text("\(String(movie.year)) • \(movie.infoSummary(l10n))")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    Text(movie.title)
                        .font(.title2.bold())
                        .foregroundColor(.white)
                    Text(movie.overview)
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.85))
                        .lineLimit(2)
                }

                Spacer(minLength: 4)

                VStack(spacing: 16) {
                    Button {
                        store.toggleList(movie)
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: store.isInList(movie) ? "checkmark" : "plus")
                                .font(.system(size: 20, weight: .semibold))
                            Text(l10n.myList)
                                .font(.system(size: 9))
                        }
                        .foregroundColor(.white)
                    }

                    Button {
                        onSelectMovie(movie)
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: "info.circle")
                                .font(.system(size: 20))
                            Text(l10n.episodes)
                                .font(.system(size: 9))
                        }
                        .foregroundColor(.white)
                    }
                }
            }
            .padding(16)
        }
        .frame(height: 430)
        .frame(maxWidth: .infinity)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.white.opacity(0.14), lineWidth: 0.8)
        )
        .padding(.horizontal, 16)
    }
}
