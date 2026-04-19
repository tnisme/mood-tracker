import Foundation

protocol MoodRepository {
    func fetchEntries() throws -> [MoodEntry]
    func fetchEntry(for date: Date) throws -> MoodEntry?
    func hasEntry(for date: Date) throws -> Bool
    func saveMood(for date: Date, rating: Int, note: String?) throws
    func updateMood(for date: Date, rating: Int, note: String?) throws
}

enum MoodRepositoryError: LocalizedError {
    case invalidRating
    case duplicateEntry

    var errorDescription: String? {
        switch self {
        case .invalidRating:
            return "Please choose a mood rating between 1 and 5."
        case .duplicateEntry:
            return "You have already logged your mood for today."
        }
    }
}
