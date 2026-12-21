import SwiftUI

struct SelectedMovieID: Identifiable {
    let id: UUID
}

@main
struct LyCuteApp: App {
    @UIApplicationDelegateAdaptor(LyCuteAppDelegate.self) private var appDelegate
    @StateObject private var store = Store()
    @State private var showLaunchIntro = true

    var body: some Scene {
        WindowGroup {
            ZStack {
                RootView()
                    .environmentObject(store)
                    .environment(\.font, .lcRegular(14.5))
                    .preferredColorScheme(.dark)

                if showLaunchIntro {
                    IntroSplashView {
                        showLaunchIntro = false
                    }
                    .transition(.opacity)
                    .zIndex(999)
                }
            }
            .onAppear {
                OrientationManager.exitToPortrait()
            }
        }
    }
}

struct RootView: View {
    @EnvironmentObject var store: Store
    @State private var selectedTab: MainTab = .home
    @State private var selectedMovie: SelectedMovieID?
    @State private var directPlayback: PlaybackRequest?
    @State private var directYouTubeTrailer: TrailerPlaybackRequest?
    @State private var showProfileSettings = false
    @State private var showDownloads = false
    @State private var showNotifications = false
    @State private var showAdminPanel = false

    var body: some View {
        Group {
            if store.currentUser == nil {
                AuthView()
            } else {
                ZStack(alignment: .bottom) {
                    Color.lcBackground.ignoresSafeArea()

                    Group {
                        switch selectedTab {
                        case .home:
                            HomeView(
                                onSelectMovie: openDetail,
                                onPlayMovie: playDirectly,
                                onPlayTrailer: playTrailerDirectly,
                                onOpenDownloads: { showDownloads = true },
                                onOpenNotifications: { showNotifications = true },
                                onOpenAdmin: { showAdminPanel = true }
                            )
                        case .clips:
                            ClipsView(
                                onSelectMovie: openDetail,
                                onPlayMovie: playDirectly,
                                onPlayTrailer: playTrailerDirectly
                            )
                        case .search:
                            SearchView(
                                onSelectMovie: openDetail,
                                onPlayMovie: playDirectly,
                                onOpenDownloads: { showDownloads = true },
                                onOpenNotifications: { showNotifications = true },
                                onOpenAdmin: { showAdminPanel = true }
                            )
                        case .myLyCute:
                            MyLyCuteView(
                                onSelectMovie: openDetail,
                                onPlayMovie: playDirectly,
                                onOpenProfileSettings: { showProfileSettings = true },
                                onOpenDownloads: { showDownloads = true },
                                onOpenNotifications: { showNotifications = true },
                                onOpenAdmin: { showAdminPanel = true }
                            )
                        }
                    }

                    FloatingGlassTabBar(selectedTab: $selectedTab)
                }
                .sheet(item: $selectedMovie) { item in
                    DetailView(movieId: item.id)
                }
                .sheet(isPresented: $showProfileSettings) {
                    AccountView(onOpenAdmin: {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                            showAdminPanel = true
                        }
                    })
                }
                .sheet(isPresented: $showDownloads) {
                    DownloadsSheetView(
                        onSelectMovie: { m in
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                                openDetail(m)
                            }
                        },
                        onPlayMovie: { m in
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                                playDirectly(m)
                            }
                        }
                    )
                }
                .sheet(isPresented: $showNotifications) {
                    NotificationsSheetView(
                        onSelectMovie: { m in
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                                openDetail(m)
                            }
                        },
                        onOpenAdmin: {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                                showAdminPanel = true
                            }
                        }
                    )
                }
                .sheet(isPresented: $showAdminPanel) {
                    NavigationStack {
                        AdminView()
                            .toolbar {
                                ToolbarItem(placement: .cancellationAction) {
                                    Button(store.l10n.close) { showAdminPanel = false }
                                }
                            }
                    }
                }
                .background(
                    Color.clear
                        .fullScreenCover(item: $directYouTubeTrailer) { req in
                            YouTubeTrailerSheetView(request: req)
                        }
                )
                .fullScreenCover(item: $directPlayback) { req in
                    PlayerView(initialRequest: req)
                }
            }
        }
    }

    private func openDetail(_ movie: Movie) {
        selectedMovie = SelectedMovieID(id: movie.id)
    }

    private func playDirectly(_ movie: Movie) {
        if let req = store.resumeRequest(for: movie) {
            OrientationManager.enterLandscapePlayer()
            directPlayback = req
        } else if movie.youtubeTrailerID != nil {
            playTrailerDirectly(movie)
        } else {
            openDetail(movie)
        }
    }

    private func playTrailerDirectly(_ movie: Movie) {
        store.markTrailerWatched(movie)
        guard let req = store.trailerRequest(for: movie) else {
            playDirectly(movie)
            return
        }
        OrientationManager.enterLandscapePlayer()
        if req.youtubeVideoID != nil {
            directYouTubeTrailer = req
        } else if let directURL = req.directStreamURL {
            directPlayback = PlaybackRequest(
                movieId: movie.id,
                movieTitle: "\(movie.title) • Trailer",
                episode: nil,
                streamURL: directURL,
                totalDurationMinutes: 3
            )
        }
    }
}
