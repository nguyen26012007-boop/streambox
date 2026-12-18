import SwiftUI

/// Lưu Danh sách của tôi và vị trí đang xem dở (UserDefaults).
final class Store: ObservableObject {
    @Published private(set) var myList: [Int] = []
    @Published private(set) var progress: [Int: Double] = [:]

    private let listKey = "myList"
    private let progressKey = "progress"

    init() {
        myList = UserDefaults.standard.array(forKey: listKey) as? [Int] ?? []
        if let raw = UserDefaults.standard.dictionary(forKey: progressKey) as? [String: Double] {
            progress = Dictionary(uniqueKeysWithValues: raw.compactMap { k, v in Int(k).map { ($0, v) } })
        }
    }

    func isInList(_ movie: Movie) -> Bool { myList.contains(movie.id) }

    func toggleList(_ movie: Movie) {
        if let i = myList.firstIndex(of: movie.id) { myList.remove(at: i) } else { myList.append(movie.id) }
        UserDefaults.standard.set(myList, forKey: listKey)
    }

    func setProgress(_ id: Int, _ seconds: Double) {
        progress[id] = seconds
        let raw = Dictionary(uniqueKeysWithValues: progress.map { (String($0.key), $0.value) })
        UserDefaults.standard.set(raw, forKey: progressKey)
    }

    func movies(from all: [Movie], ids: [Int]) -> [Movie] {
        ids.compactMap { id in all.first { $0.id == id } }
    }
}
