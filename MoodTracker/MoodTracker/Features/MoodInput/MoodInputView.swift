import SwiftUI

struct MoodInputView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: MoodInputViewModel
    private let onMoodSaved: (() -> Void)?
    private let onCancel: (() -> Void)?

    init(
        repository: any MoodRepository,
        editingDate: Date = .now,
        isEditingEntry: Bool = false,
        onMoodSaved: (() -> Void)? = nil,
        onCancel: (() -> Void)? = nil
    ) {
        _viewModel = StateObject(
            wrappedValue: MoodInputViewModel(
                repository: repository,
                editingDate: editingDate,
                isEditingEntry: isEditingEntry
            )
        )
        self.onMoodSaved = onMoodSaved
        self.onCancel = onCancel
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(viewModel.isEditingMode ? "Edit selected mood" : "Log today's mood")
                            .font(.headline)

                        Text(viewModel.helperText)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                }

                Section("How are you feeling today?") {
                    moodSelector

                    Text(viewModel.selectedMood.title)
                        .font(.headline)

                    Text(ratingDescription(for: viewModel.selectedMood))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    }

                Section("Optional note") {
                    TextField("Add a short note", text: $viewModel.note, axis: .vertical)
                        .lineLimit(3...6)
                        .disabled(false)
                }

                if let existingEntry = viewModel.existingEntry {
                    Section(viewModel.isEditingMode ? "Selected entry" : "Today's entry") {
                        LabeledContent("Date", value: existingEntry.date.formatted(date: .abbreviated, time: .shortened))
                        LabeledContent("Rating", value: "\(existingEntry.rating)/5")

                        if let note = existingEntry.note, !note.isEmpty {
                            Text(note)
                                .font(.body)
                        }
                    }
                }

                if let successMessage = viewModel.successMessage {
                    Section {
                        Text(successMessage)
                            .foregroundStyle(.green)
                    }
                }

                if let errorMessage = viewModel.errorMessage {
                    Section {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle(viewModel.screenTitle)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        if viewModel.isEditingMode {
                            dismiss()
                        } else {
                            onCancel?()
                        }
                    } label: {
                        if viewModel.isEditingMode {
                            Text("Cancel")
                        } else {
                            HStack(spacing: 4) {
                                Image(systemName: "chevron.backward")
                                Text("Back")
                            }
                        }
                    }
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    Button(viewModel.isEditingMode ? "Update" : "Save") {
                        viewModel.saveMood()
                        if viewModel.errorMessage == nil {
                            onMoodSaved?()
                        }
                    }
                    .disabled(viewModel.isSaving)
                    .bold()
                }
            }
        }
        .onAppear {
            viewModel.loadEntry()
        }
    }

    private var moodSelector: some View {
        HStack(spacing: 14) {
            ForEach(MoodType.allCases) { mood in
                Button {
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.72)) {
                        viewModel.selectedMood = mood
                    }
                } label: {
                    let isSelected = viewModel.selectedMood == mood

                    Image(systemName: mood.icon)
                        .font(.system(size: isSelected ? 28 : 22, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: isSelected ? 58 : 48, height: isSelected ? 58 : 48)
                        .background(
                            Circle()
                                .fill(mood.color)
                        )
                        .overlay {
                            Circle()
                                .stroke(isSelected ? Color.primary : .clear, lineWidth: 3)
                        }
                        .shadow(color: mood.color.opacity(isSelected ? 0.45 : 0), radius: 10, y: 4)
                        .scaleEffect(isSelected ? 1.05 : 1)
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }

    private func ratingDescription(for mood: MoodType) -> String {
        switch mood {
        case .veryBad:
            return "Very bad day"
        case .bad:
            return "A bit rough"
        case .neutral:
            return "Steady and neutral"
        case .good:
            return "Feeling good"
        case .great:
            return "Feeling great"
        }
    }
}
