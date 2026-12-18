import SwiftUI

struct MovieEditorView: View {
    struct EpisodeDraft: Identifiable {
        let id = UUID()
        let isNew: Bool
        let episode: Episode
    }

    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss

    let existingMovie: Movie?

    @State private var title: String
    @State private var tagline: String
    @State private var yearText: String
    @State private var rating: String
    @State private var genre: String
    @State private var duration: String
    @State private var overview: String
    @State private var cast: String
    @State private var creator: String
    @State private var movieType: MovieType
    @State private var videoURLString: String
    @State private var episodes: [Episode]
    @State private var posterURLString: String
    @State private var backdropURLString: String
    @State private var selectedPreset: ColorPreset
    @State private var isTop10: Bool
    @State private var isRecentlyAdded: Bool
    @State private var isOnlyOnLyCute: Bool

    @State private var episodeDraft: EpisodeDraft?
    @State private var errorMessage: String?

    private let ratings = ["P", "K", "T13", "T16", "T18"]

    init(existingMovie: Movie?) {
        self.existingMovie = existingMovie
        let m = existingMovie
        _title = State(initialValue: m?.title ?? "")
        _tagline = State(initialValue: m?.tagline ?? "")
        _yearText = State(initialValue: String(m?.year ?? Calendar.current.component(.year, from: Date())))
        _rating = State(initialValue: m?.rating ?? "T16")
        _genre = State(initialValue: m?.genre ?? "Kịch tính")
        _duration = State(initialValue: m?.duration ?? "95p")
        _overview = State(initialValue: m?.overview ?? "")
        _cast = State(initialValue: m?.cast ?? "")
        _creator = State(initialValue: m?.creator ?? "")
        _movieType = State(initialValue: m?.type ?? .single)
        _videoURLString = State(initialValue: m?.videoURLString ?? "")
        _episodes = State(initialValue: m?.sortedEpisodes ?? [])
        _posterURLString = State(initialValue: m?.posterURLString ?? "")
        _backdropURLString = State(initialValue: m?.backdropURLString ?? "")
        _isTop10 = State(initialValue: m?.isTop10 ?? false)
        _isRecentlyAdded = State(initialValue: m?.isRecentlyAdded ?? true)
        _isOnlyOnLyCute = State(initialValue: m?.isOnlyOnLyCute ?? false)

        let matchedPreset = ColorPreset.allCases.first { $0.hexes == m?.colorHexes } ?? .crimson
        _selectedPreset = State(initialValue: matchedPreset)
    }

    var body: some View {
        let l10n = store.l10n
        let isVi = store.language == .vi

        NavigationStack {
            Form {
                Section(isVi ? "Loại phim" : "Format") {
                    Picker("", selection: $movieType) {
                        Text(l10n.singleMovieType).tag(MovieType.single)
                        Text(l10n.seriesMovieType).tag(MovieType.series)
                    }
                    .pickerStyle(.segmented)
                }

                Section(isVi ? "Thông tin phim" : "Title Details") {
                    TextField(isVi ? "Tên phim *" : "Title *", text: $title)
                    TextField(isVi ? "Khẩu hiệu / Tiêu đề phụ" : "Tagline", text: $tagline)
                    TextField(isVi ? "Thể loại (VD: Kịch tính, Hành động...)" : "Genre", text: $genre)
                    HStack {
                        Text(isVi ? "Năm phát hành" : "Release Year")
                        Spacer()
                        TextField("2026", text: $yearText)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 90)
                    }
                    Picker(isVi ? "Độ tuổi" : "Maturity Rating", selection: $rating) {
                        ForEach(ratings, id: \.self) { r in
                            Text(r).tag(r)
                        }
                    }
                    if movieType == .single {
                        TextField(isVi ? "Thời lượng (VD: 108p)" : "Duration (e.g. 108m)", text: $duration)
                    }
                }

                Section(isVi ? "Nội dung / Mô tả phim" : "Synopsis / Content") {
                    TextEditor(text: $overview)
                        .frame(minHeight: 100)
                    TextField(isVi ? "Diễn viên (phân cách bằng dấu phẩy)" : "Cast", text: $cast)
                    TextField(isVi ? "Tác giả / Đạo diễn" : "Creator / Director", text: $creator)
                }

                Section(isVi ? "Ảnh bìa & Nhãn hiển thị" : "Artwork & Badges") {
                    TextField(isVi ? "Link Poster dọc HTTPS (tùy chọn)" : "Poster URL (optional)", text: $posterURLString)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.URL)
                    TextField(isVi ? "Link Ảnh ngang Backdrop HTTPS (tùy chọn)" : "Backdrop URL (optional)", text: $backdropURLString)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.URL)
                    Picker(isVi ? "Màu bìa mặc định" : "Theme Color", selection: $selectedPreset) {
                        ForEach(ColorPreset.allCases) { preset in
                            HStack {
                                Circle()
                                    .fill(Color(hex: preset.hexes[0]))
                                    .frame(width: 14, height: 14)
                                Text(preset.rawValue)
                            }
                            .tag(preset)
                        }
                    }
                    Toggle("TOP 10", isOn: $isTop10)
                    Toggle(l10n.recentlyAdded, isOn: $isRecentlyAdded)
                    Toggle(l10n.onlyOnLyCute, isOn: $isOnlyOnLyCute)
                }

                if movieType == .single {
                    Section(isVi ? "Nguồn phát (Phim dài — 1 tập)" : "Video Source (Single Movie)") {
                        TextField(isVi ? "Link video (.m3u8 hoặc .mp4) *" : "Video URL (.m3u8 or .mp4) *", text: $videoURLString)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .keyboardType(.URL)
                        Menu(isVi ? "Điền nhanh link thử nghiệm" : "Fill Sample HLS Stream") {
                            ForEach(MockData.sampleStreamURLs) { sample in
                                Button(sample.name) {
                                    videoURLString = sample.url
                                }
                            }
                        }
                        .font(.caption)
                    }
                } else {
                    Section("\(l10n.tabEpisodes) (\(episodes.count))") {
                        Button {
                            let lastSeason = episodes.map(\.season).max() ?? 1
                            let nextNum = (episodes.filter { $0.season == lastSeason }.map(\.number).max() ?? 0) + 1
                            let draftEp = Episode(
                                season: lastSeason,
                                number: nextNum,
                                title: isVi ? "Tập \(nextNum)" : "Episode \(nextNum)",
                                duration: "45p",
                                durationMinutes: 45,
                                overview: "",
                                videoURLString: ""
                            )
                            episodeDraft = EpisodeDraft(isNew: true, episode: draftEp)
                        } label: {
                            Label(l10n.addEpisode, systemImage: "plus.circle.fill")
                                .foregroundColor(.lcRed)
                        }

                        if episodes.isEmpty {
                            Text(isVi
                                 ? "Chưa có tập nào. Bấm 'Thêm tập mới' để thêm từng tập."
                                 : "No episodes yet. Tap 'Add Episode' above.")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        } else {
                            let sorted = episodes.sorted {
                                $0.season != $1.season ? $0.season < $1.season : $0.number < $1.number
                            }
                            ForEach(sorted) { ep in
                                HStack {
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text("\(ep.shortCode) — \(ep.title)")
                                            .font(.subheadline.bold())
                                        Text(ep.duration + (ep.overview.isEmpty ? "" : " • \(ep.overview)"))
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                            .lineLimit(1)
                                    }
                                    Spacer()
                                    Button {
                                        episodeDraft = EpisodeDraft(isNew: false, episode: ep)
                                    } label: {
                                        Image(systemName: "pencil")
                                            .foregroundColor(.white)
                                    }
                                    .buttonStyle(.borderless)
                                }
                            }
                            .onDelete { offsets in
                                let idsToRemove = Set(offsets.map { sorted[$0].id })
                                episodes.removeAll { idsToRemove.contains($0.id) }
                            }
                        }
                    }
                }

                if let err = errorMessage {
                    Section {
                        Text(err).foregroundColor(.lcRed)
                    }
                }
            }
            .navigationTitle(existingMovie == nil ? l10n.postTitle : l10n.editTitleHeader)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(l10n.cancel) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(existingMovie == nil ? l10n.postBtn : l10n.save) {
                        saveMovie()
                    }
                    .bold()
                }
            }
            .sheet(item: $episodeDraft) { draft in
                EpisodeEditorView(episode: draft.episode, isNew: draft.isNew) { savedEp in
                    if draft.isNew {
                        episodes.append(savedEp)
                    } else if let idx = episodes.firstIndex(where: { $0.id == savedEp.id }) {
                        episodes[idx] = savedEp
                    }
                }
            }
        }
    }

    private func saveMovie() {
        let isVi = store.language == .vi
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanTitle.isEmpty else {
            errorMessage = isVi ? "Vui lòng nhập tên phim." : "Please enter a title."
            return
        }
        let cleanGenre = genre.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalGenre = cleanGenre.isEmpty ? (isVi ? "Tổng hợp" : "General") : cleanGenre
        let parsedYear = Int(yearText.trimmingCharacters(in: .whitespacesAndNewlines))
            ?? Calendar.current.component(.year, from: Date())
        let cleanOverview = overview.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanVideo = videoURLString.trimmingCharacters(in: .whitespacesAndNewlines)

        if movieType == .single {
            guard !cleanVideo.isEmpty, URL(string: cleanVideo) != nil else {
                errorMessage = isVi
                    ? "Phim dài cần nhập 1 link video hợp lệ (.m3u8 hoặc .mp4)."
                    : "Single movie requires a valid video URL (.m3u8 or .mp4)."
                return
            }
        } else {
            guard !episodes.isEmpty else {
                errorMessage = isVi
                    ? "Phim tập cần có ít nhất 1 tập."
                    : "Series requires at least 1 episode."
                return
            }
        }

        let sortedEps = episodes.sorted {
            $0.season != $1.season ? $0.season < $1.season : $0.number < $1.number
        }
        let parsedMins = Int(duration.filter(\.isNumber)) ?? 90
        let finalDuration = movieType == .series
            ? "\(sortedEps.count) tập"
            : (duration.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "90p" : duration.trimmingCharacters(in: .whitespacesAndNewlines))

        let movie = Movie(
            id: existingMovie?.id ?? UUID(),
            title: cleanTitle,
            tagline: tagline.trimmingCharacters(in: .whitespacesAndNewlines),
            year: parsedYear,
            rating: rating,
            genre: finalGenre,
            tags: [movieType == .series ? "Series" : (isVi ? "Phim dài" : "Movie"), finalGenre],
            duration: finalDuration,
            durationMinutes: max(1, parsedMins),
            overview: cleanOverview.isEmpty ? (isVi ? "Chưa có mô tả nội dung." : "No description yet.") : cleanOverview,
            cast: cast.trimmingCharacters(in: .whitespacesAndNewlines),
            creator: creator.trimmingCharacters(in: .whitespacesAndNewlines),
            type: movieType,
            videoURLString: movieType == .single ? cleanVideo : "",
            episodes: movieType == .series ? sortedEps : [],
            posterURLString: posterURLString.trimmingCharacters(in: .whitespacesAndNewlines),
            backdropURLString: backdropURLString.trimmingCharacters(in: .whitespacesAndNewlines),
            colorHexes: selectedPreset.hexes,
            isTop10: isTop10,
            isRecentlyAdded: isRecentlyAdded,
            isOnlyOnLyCute: isOnlyOnLyCute,
            hasDolbyVision: true
        )

        if existingMovie == nil {
            store.addMovie(movie)
        } else {
            store.updateMovie(movie)
        }
        dismiss()
    }
}

struct EpisodeEditorView: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss

    let episodeId: UUID
    let isNew: Bool
    let onSave: (Episode) -> Void

    @State private var season: Int
    @State private var number: Int
    @State private var title: String
    @State private var duration: String
    @State private var overview: String
    @State private var videoURLString: String
    @State private var thumbnailURLString: String
    @State private var errorMessage: String?

    init(episode: Episode, isNew: Bool, onSave: @escaping (Episode) -> Void) {
        self.episodeId = episode.id
        self.isNew = isNew
        self.onSave = onSave
        _season = State(initialValue: max(1, episode.season))
        _number = State(initialValue: max(1, episode.number))
        _title = State(initialValue: episode.title)
        _duration = State(initialValue: episode.duration)
        _overview = State(initialValue: episode.overview)
        _videoURLString = State(initialValue: episode.videoURLString)
        _thumbnailURLString = State(initialValue: episode.thumbnailURLString)
    }

    var body: some View {
        let l10n = store.l10n
        let isVi = store.language == .vi
        NavigationStack {
            Form {
                Section(isVi ? "Thông tin tập" : "Episode Info") {
                    Stepper(isVi ? "Phần (Mùa): \(season)" : "Season: \(season)", value: $season, in: 1...50)
                    Stepper(isVi ? "Tập số: \(number)" : "Episode #: \(number)", value: $number, in: 1...999)
                    TextField(isVi ? "Tên tập *" : "Episode Title *", text: $title)
                    TextField(isVi ? "Thời lượng (VD: 48p)" : "Duration (e.g. 48m)", text: $duration)
                }

                Section(isVi ? "Nội dung tập" : "Episode Synopsis") {
                    TextEditor(text: $overview)
                        .frame(minHeight: 80)
                }

                Section(isVi ? "Link video & Ảnh tập" : "Stream & Thumbnail") {
                    TextField(isVi ? "Link .m3u8 hoặc .mp4 *" : "Video URL (.m3u8 or .mp4) *", text: $videoURLString)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.URL)
                    TextField(isVi ? "Link ảnh thu nhỏ (tùy chọn)" : "Thumbnail URL (optional)", text: $thumbnailURLString)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.URL)
                    Menu(isVi ? "Điền nhanh link thử nghiệm" : "Fill Sample HLS Stream") {
                        ForEach(MockData.sampleStreamURLs) { sample in
                            Button(sample.name) {
                                videoURLString = sample.url
                            }
                        }
                    }
                    .font(.caption)
                }

                if let err = errorMessage {
                    Section {
                        Text(err).foregroundColor(.lcRed)
                    }
                }
            }
            .navigationTitle(isNew ? l10n.addEpisode : "\(l10n.editEpisode) P\(season):T\(number)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(l10n.cancel) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(l10n.save) {
                        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
                        let cleanURL = videoURLString.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !cleanTitle.isEmpty else {
                            errorMessage = isVi ? "Vui lòng nhập tên tập." : "Please enter episode title."
                            return
                        }
                        guard !cleanURL.isEmpty, URL(string: cleanURL) != nil else {
                            errorMessage = isVi ? "Vui lòng nhập link video hợp lệ." : "Please enter a valid video URL."
                            return
                        }
                        let mins = Int(duration.filter(\.isNumber)) ?? 45
                        let saved = Episode(
                            id: episodeId,
                            season: season,
                            number: number,
                            title: cleanTitle,
                            duration: duration.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "45p" : duration.trimmingCharacters(in: .whitespacesAndNewlines),
                            durationMinutes: max(1, mins),
                            overview: overview.trimmingCharacters(in: .whitespacesAndNewlines),
                            videoURLString: cleanURL,
                            thumbnailURLString: thumbnailURLString.trimmingCharacters(in: .whitespacesAndNewlines)
                        )
                        onSave(saved)
                        dismiss()
                    }
                    .bold()
                }
            }
        }
    }
}
