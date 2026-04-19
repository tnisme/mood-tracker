import SwiftUI

struct DashboardView: View {
    @StateObject private var viewModel: DashboardViewModel
    private let onLogMoodTap: () -> Void
    private let repository: any MoodRepository
    @State private var isShowingEditSheet = false

    init(repository: any MoodRepository, onLogMoodTap: @escaping () -> Void = {}) {
        _viewModel = StateObject(wrappedValue: DashboardViewModel(repository: repository))
        self.onLogMoodTap = onLogMoodTap
        self.repository = repository
    }

    var body: some View {
        NavigationStack {
            // Full-screen calendar — no padding, no scrollView wrapper
            CalendarContainerView(
                viewModel: viewModel,
                onDateSelect: handleDateSelection(_:)
            )
            .ignoresSafeArea(edges: .bottom)
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // Left: back-to-year button (always visible in month view)
                ToolbarItem(placement: .topBarLeading) {
                    if viewModel.zoomLevel == .month {
                        Button {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                viewModel.zoomLevel = .year
                            }
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 16, weight: .semibold))
                                Text(viewModel.displayedMonth.formatted(.dateTime.year()))
                                    .font(.system(size: 16, weight: .semibold))
                            }
                        }
                    }
                }
            }
            .overlay(alignment: .bottom) {
                if let errorMessage = viewModel.errorMessage {
                    Text(errorMessage)
                        .font(.footnote)
                        .foregroundStyle(.red)
                        .padding()
                }
            }
        }
        .onAppear {
            viewModel.loadEntries()
            viewModel.zoomLevel = .year
            viewModel.displayedMonth = Calendar.current.startOfMonth(for: .now)
        }
        .sheet(isPresented: $isShowingEditSheet, onDismiss: {
            viewModel.loadEntries()
            viewModel.selectDate(nil)
        }) {
            if let selectedDate = viewModel.selectedDate {
                MoodInputView(
                    repository: repository,
                    editingDate: selectedDate,
                    isEditingEntry: true,
                    onMoodSaved: {
                        viewModel.loadEntries()
                        isShowingEditSheet = false
                    }
                )
            }
        }
        .onChange(of: viewModel.zoomLevel) { _, _ in
            viewModel.selectDate(nil)
        }
    }

    private func handleDateSelection(_ date: Date?) {
        guard let date,
              viewModel.hasEntry(for: date),
              Calendar.current.isDateInToday(date) else { return }
        viewModel.selectDate(date)
        isShowingEditSheet = true
    }
}
