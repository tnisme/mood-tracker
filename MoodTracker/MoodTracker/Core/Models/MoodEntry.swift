import Foundation
import SwiftData

@Model
final class MoodEntry {
    var date: Date
    var rating: Int
    var note: String?

    init(date: Date = .now, rating: Int, note: String? = nil) {
        self.date = date
        self.rating = rating
        self.note = note
    }
}
