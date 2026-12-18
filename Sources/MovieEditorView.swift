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
    @State private var yearText: String
    @State private var rating: String
    @State private var genre: String
    @State private var duration: String
    @State private var overview: String
    @State private var movieType: MovieType
    @State private var videoURLString: String
    @State private var episodes: [Episode]
    @State private var posterURLString: String
    @State private var selectedPreset: ColorPreset

    @State private var episodeDraft: EpisodeDraft?
    @State private var errorMessage: String?

    private let ratings = ["P", "K", "T13", "T16", "T18"]

    init(existingMovie: Movie?) {
        self.existingMovie = existingMovie
        let m = existingMovie
        _title = State(initialValue: m?.title ?? "")
        _yearText = State(initialValue: String(m?.year ?? Calendar.current.component(.year, from: Date())))
        _rating = State(initialValue: m?.rating ?? "T13")
        _genre = State(initialValue: m?.genre ?? "Hành động")
        _duration = State(initialValue: m?.duration ?? "90 phút")
        _overview = State(initialValue: m?.overview ?? "")
        _movieType = State(initialValue: m?.type ?? .single)
        _videoURLString = State(initialValue: m?.videoURLString ?? "")
        _episodes = State(initialValue: m?.sortedEpisodes ?? [])
        _posterURLString = State(initialValue: m?.posterURLString ?? "")

        let matchedPreset = ColorPreset.allCases.first { $0.hexes == m?.colorHexes } ?? .crimson
        _selectedPreset = State(initialValue: matchedPreset)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Loại phim") {
                    Picker("Định dạng", selection: $movieType) {
                        ForEach(MovieType.allCases, id: \.self) { t in
                            Text(t.displayName).tag(t)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Thông tin phim") {
                    TextField("Tên phim *", text: $title)
                    TextField("Thể loại (VD: Hành động, Hoạt hình...)", text: $genre)
                    HStack {
                        Text("Năm phát hành")
                        Spacer()
                        TextField("2026", text: $yearText)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 90)
                    }
                    Picker("Độ tuổi", selection: $rating) {
                        ForEach(ratings, id: \.self) { r in
                            Text(r).tag(r)
                        }
                    }
                    if movieType == .single {
                        TextField("Thời lượng (VD: 120 phút)", text: $duration)
                    }
                }

                Section("Nội dung / Mô tả phim") {
                    TextEditor(text: $overview)
                        .frame(minHeight: 100)
                }

                Section("Ảnh bìa & Màu sắc") {
                    TextField("Link ảnh Poster HTTPS (tùy chọn)", text: $posterURLString)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.URL)
                    Picker("Màu nền mặc định", selection: $selectedPreset) {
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
                }

                if movieType == .single {
                    Section("Nguồn phát (Phim dài — 1 tập)") {
                        TextField("Link video (.m3u8 hoặc .mp4) *", text: $videoURLString)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .keyboardType(.URL)
                        Menu("Điền nhanh link thử nghiệm") {
                            ForEach(MockData.sampleStreamURLs) { sample in
                                Button(sample.name) {
                                    videoURLString = sample.url
                                }
                            }
                        }
                        .font(.caption)
                    }
                } else {
                    Section("Danh sách tập (\(episodes.count) tập)") {
                        Button {
                            let nextNum = (episodes.map(\.number).max() ?? 0) + 1
                            let draftEp = Episode(
                                number: nextNum,
                                title: "Tập \(nextNum)",
                                duration: "45 phút",
                                overview: "",
                                videoURLString: ""
                            )
                            episodeDraft = EpisodeDraft(isNew: true, episode: draftEp)
                        } label: {
                            Label("Thêm tập mới", systemImage: "plus.circle.fill")
                                .foregroundColor(.sbRed)
                        }

                        if episodes.isEmpty {
                            Text("Chưa có tập nào. Bấm 'Thêm tập mới' để thêm từng tập.")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        } else {
                            ForEach(episodes.sorted { $0.number < $1.number }) { ep in
                                HStack {
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text("Tập \(ep.number): \(ep.title)")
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
                                let sorted = episodes.sorted { $0.number < $1.number }
                                let idsToRemove = Set(offsets.map { sorted[$0].id })
                                episodes.removeAll { idsToRemove.contains($0.id) }
                            }
                        }
                    }
                }

                if let err = errorMessage {
                    Section {
                        Text(err).foregroundColor(.sbRed)
                    }
                }
            }
            .navigationTitle(existingMovie == nil ? "Đăng phim mới" : "Chỉnh sửa phim")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Hủy") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(existingMovie == nil ? "Đăng" : "Lưu") {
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
                    episodes.sort { $0.number < $1.number }
                }
            }
        }
    }

    private func saveMovie() {
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanTitle.isEmpty else {
            errorMessage = "Vui lòng nhập tên phim."
            return
        }
        let cleanGenre = genre.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalGenre = cleanGenre.isEmpty ? "Tổng hợp" : cleanGenre
        let parsedYear = Int(yearText.trimmingCharacters(in: .whitespacesAndNewlines))
            ?? Calendar.current.component(.year, from: Date())
        let cleanOverview = overview.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanVideo = videoURLString.trimmingCharacters(in: .whitespacesAndNewlines)

        if movieType == .single {
            guard !cleanVideo.isEmpty, URL(string: cleanVideo) != nil else {
                errorMessage = "Phim dài cần nhập 1 link video hợp lệ (.m3u8 hoặc .mp4)."
                return
            }
        } else {
            guard !episodes.isEmpty else {
                errorMessage = "Phim tập cần có ít nhất 1 tập. Bấm 'Thêm tập mới' bên trên."
                return
            }
        }

        let finalDuration: String = movieType == .series
            ? "\(episodes.count) tập"
            : (duration.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "90 phút" : duration.trimmingCharacters(in: .whitespacesAndNewlines))

        let movie = Movie(
            id: existingMovie?.id ?? UUID(),
            title: cleanTitle,
            year: parsedYear,
            rating: rating,
            genre: finalGenre,
            duration: finalDuration,
            overview: cleanOverview.isEmpty ? "Chưa có mô tả nội dung." : cleanOverview,
            type: movieType,
            videoURLString: movieType == .single ? cleanVideo : "",
            episodes: movieType == .series ? episodes.sorted { $0.number < $1.number } : [],
            posterURLString: posterURLString.trimmingCharacters(in: .whitespacesAndNewlines),
            colorHexes: selectedPreset.hexes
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
    @Environment(\.dismiss) private var dismiss

    let episodeId: UUID
    let isNew: Bool
    let onSave: (Episode) -> Void

    @State private var number: Int
    @State private var title: String
    @State private var duration: String
    @State private var overview: String
    @State private var videoURLString: String
    @State private var errorMessage: String?

    init(episode: Episode, isNew: Bool, onSave: @escaping (Episode) -> Void) {
        self.episodeId = episode.id
        self.isNew = isNew
        self.onSave = onSave
        _number = State(initialValue: max(1, episode.number))
        _title = State(initialValue: episode.title)
        _duration = State(initialValue: episode.duration)
        _overview = State(initialValue: episode.overview)
        _videoURLString = State(initialValue: episode.videoURLString)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Thông tin tập") {
                    Stepper("Tập số: \(number)", value: $number, in: 1...999)
                    TextField("Tên tập *", text: $title)
                    TextField("Thời lượng (VD: 45 phút)", text: $duration)
                }

                Section("Nội dung tập") {
                    TextEditor(text: $overview)
                        .frame(minHeight: 80)
                }

                Section("Link video tập này") {
                    TextField("Link .m3u8 hoặc .mp4 *", text: $videoURLString)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.URL)
                    Menu("Điền nhanh link thử nghiệm") {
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
                        Text(err).foregroundColor(.sbRed)
                    }
                }
            }
            .navigationTitle(isNew ? "Thêm tập mới" : "Sửa Tập \(number)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Hủy") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Lưu") {
                        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
                        let cleanURL = videoURLString.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !cleanTitle.isEmpty else {
                            errorMessage = "Vui lòng nhập tên tập."
                            return
                        }
                        guard !cleanURL.isEmpty, URL(string: cleanURL) != nil else {
                            errorMessage = "Vui lòng nhập link video hợp lệ (.m3u8 hoặc .mp4)."
                            return
                        }
                        let saved = Episode(
                            id: episodeId,
                            number: number,
                            title: cleanTitle,
                            duration: duration.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "45 phút" : duration.trimmingCharacters(in: .whitespacesAndNewlines),
                            overview: overview.trimmingCharacters(in: .whitespacesAndNewlines),
                            videoURLString: cleanURL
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
