import Foundation
internal import Combine

@MainActor
final class MoodInputViewModel: ObservableObject {
    @Published var selectedMood: MoodType = .neutral
    @Published var note: String = ""
    @Published private(set) var existingEntry: MoodEntry?
    @Published private(set) var isSaving = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var successMessage: String?

    private let repository: any MoodRepository
    private let editingDate: Date
    private let isEditingEntry: Bool

    init(repository: any MoodRepository, editingDate: Date = .now, isEditingEntry: Bool = false) {
        self.repository = repository
        self.editingDate = editingDate
        self.isEditingEntry = isEditingEntry
    }

    var hasSavedToday: Bool {
        !isEditingEntry && existingEntry != nil
    }

    var isLoggedForDisplayedDay: Bool {
        existingEntry != nil
    }

    var screenTitle: String {
        isEditingEntry ? "Edit Mood" : "Today"
    }

    var isEditingMode: Bool {
        isEditingEntry
    }

    var primaryButtonTitle: String {
        if isEditingEntry {
            return "Update Mood"
        }

        return isLoggedForDisplayedDay ? "Update Today's Mood" : "Save Today's Mood"
    }

    var helperText: String {
        if isEditingEntry {
            return "Update the mood and note for this day."
        }

        return isLoggedForDisplayedDay
            ? "You already logged today. Adjust your mood and tap Update."
            : "Choose a mood and tap Save to log today."
    }

    var selectedRating: Int {
        selectedMood.rating
    }

    func loadEntry() {
        do {
            let entry = try repository.fetchEntry(for: editingDate)
            existingEntry = entry
            errorMessage = nil

            if let entry {
                selectedMood = MoodType.from(rating: entry.rating)
                note = entry.note ?? ""
            } else {
                selectedMood = .neutral
                note = ""
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func saveMood() {
        isSaving = true
        defer { isSaving = false }

        do {
            if isEditingEntry {
                try repository.updateMood(for: editingDate, rating: selectedMood.rating, note: note)
                successMessage = "Mood updated."
            } else {
                if existingEntry != nil {
                    try repository.updateMood(for: editingDate, rating: selectedMood.rating, note: note)
                    successMessage = "Mood updated."
                } else {
                    try repository.saveMood(for: editingDate, rating: selectedMood.rating, note: note)
                    successMessage = "Mood saved for today."
                }
            }

            errorMessage = nil
            loadEntry()
        } catch {
            successMessage = nil
            errorMessage = error.localizedDescription
        }
    }
}
