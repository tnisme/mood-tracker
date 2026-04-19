import Foundation
import SwiftData

struct SwiftDataMoodRepository: MoodRepository {
    private let modelContext: ModelContext
    private let calendar: Calendar

    init(modelContext: ModelContext, calendar: Calendar = .current) {
        self.modelContext = modelContext
        self.calendar = calendar
    }

    func fetchEntries() throws -> [MoodEntry] {
        let descriptor = FetchDescriptor<MoodEntry>(
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )

        return try modelContext.fetch(descriptor)
    }

    func fetchEntry(for date: Date) throws -> MoodEntry? {
        let bounds = calendar.dayBounds(for: date)
        let start = bounds.start
        let end = bounds.end

        let predicate = #Predicate<MoodEntry> { entry in
            entry.date >= start && entry.date < end
        }

        var descriptor = FetchDescriptor<MoodEntry>(predicate: predicate)
        descriptor.fetchLimit = 1

        return try modelContext.fetch(descriptor).first
    }

    func hasEntry(for date: Date) throws -> Bool {
        try fetchEntry(for: date) != nil
    }

    func saveMood(for date: Date = .now, rating: Int, note: String?) throws {
        guard (1...5).contains(rating) else {
            throw MoodRepositoryError.invalidRating
        }

        guard try !hasEntry(for: date) else {
            throw MoodRepositoryError.duplicateEntry
        }

        let trimmedNote = note?.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalizedNote = trimmedNote?.isEmpty == true ? nil : trimmedNote

        let entry = MoodEntry(date: date, rating: rating, note: normalizedNote)
        modelContext.insert(entry)
        try modelContext.save()
    }

    func updateMood(for date: Date, rating: Int, note: String?) throws {
        guard (1...5).contains(rating) else {
            throw MoodRepositoryError.invalidRating
        }

        guard let entry = try fetchEntry(for: date) else {
            try saveMood(for: date, rating: rating, note: note)
            return
        }

        let trimmedNote = note?.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalizedNote = trimmedNote?.isEmpty == true ? nil : trimmedNote

        entry.rating = rating
        entry.note = normalizedNote
        try modelContext.save()
    }
}
