import Foundation
internal import Combine

@MainActor
final class DashboardViewModel: ObservableObject {
    @Published private(set) var entries: [MoodEntry] = []
    @Published private(set) var errorMessage: String?
    @Published var displayedMonth: Date
    @Published var zoomLevel: CalendarZoomLevel = .year
    @Published var selectedDate: Date?

    private let repository: any MoodRepository
    private let calendar: Calendar

    init(repository: any MoodRepository, calendar: Calendar = .current) {
        self.repository = repository
        self.calendar = calendar
        self.displayedMonth = calendar.startOfMonth(for: .now)
    }

    func loadEntries() {
        do {
            entries = try repository.fetchEntries()
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    var monthTitle: String {
        switch zoomLevel {
        case .month:
            return displayedMonth.formatted(.dateTime.month(.wide).year())
        case .year:
            return displayedMonth.formatted(.dateTime.year())
        }
    }

    var hasLoggedToday: Bool {
        entries.contains { entry in
            calendar.isDateInToday(entry.date)
        }
    }

    var weekdaySymbols: [String] {
        let mondayFirst = [2, 3, 4, 5, 6, 7, 1]
        return mondayFirst.map { calendar.veryShortWeekdaySymbols[$0 - 1] }
    }

    var dayRatings: [Date: Int] {
        Dictionary(
            uniqueKeysWithValues: entries.map { entry in
                (calendar.startOfDay(for: entry.date), entry.rating)
            }
        )
    }


    func days(for month: Date) -> [Date?] {
        guard let firstMonthInterval = calendar.dateInterval(of: .month, for: month),
              let rangeEndMonth = calendar.date(byAdding: .month, value: 1, to: month),
              let lastVisibleDate = calendar.date(byAdding: .day, value: -1, to: rangeEndMonth)
        else {
            return []
        }

        let firstDay = firstMonthInterval.start
        let leadingEmptyDays = leadingPaddingDays(for: firstDay)

        var days = Array<Date?>(repeating: nil, count: leadingEmptyDays)

        var currentDate = firstDay
        while currentDate <= lastVisibleDate {
            days.append(currentDate)

            guard let nextDate = calendar.date(byAdding: .day, value: 1, to: currentDate) else {
                break
            }

            currentDate = nextDate
        }

        let trailingEmptyDays = (7 - (days.count % 7)) % 7
        days.append(contentsOf: Array<Date?>(repeating: nil, count: trailingEmptyDays))

        return days
    }

    func rating(for date: Date?) -> Int? {
        guard let date else {
            return nil
        }

        return dayRatings[calendar.startOfDay(for: date)]
    }

    func moodType(for date: Date?) -> MoodType? {
        guard let rating = rating(for: date) else {
            return nil
        }

        return MoodType.from(rating: rating)
    }

    func selectDate(_ date: Date?) {
        selectedDate = date
    }

    func isToday(_ date: Date?) -> Bool {
        guard let date else {
            return false
        }

        return calendar.isDateInToday(date)
    }

    func isSelected(_ date: Date?) -> Bool {
        guard let date, let selectedDate else {
            return false
        }

        return calendar.isDate(date, inSameDayAs: selectedDate)
    }

    func hasEntry(for date: Date?) -> Bool {
        rating(for: date) != nil
    }

    func goToPreviousMonth() {
        guard let previousMonth = calendar.date(byAdding: .month, value: zoomLevel == .year ? -12 : -1, to: displayedMonth) else {
            return
        }
        displayedMonth = calendar.startOfMonth(for: previousMonth)
    }

    func goToNextMonth() {
        guard let nextMonth = calendar.date(byAdding: .month, value: zoomLevel == .year ? 12 : 1, to: displayedMonth) else {
            return
        }
        displayedMonth = calendar.startOfMonth(for: nextMonth)
    }

    var selectedEntry: MoodEntry? {
        guard let selectedDate else {
            return nil
        }

        return entries.first { entry in
            calendar.isDate(entry.date, inSameDayAs: selectedDate)
        }
    }

    private var startMonthForRange: Date? {
        let anchorMonth = calendar.startOfMonth(for: displayedMonth)

        switch zoomLevel {
        case .month:
            return anchorMonth
        case .year:
            guard let yearInterval = calendar.dateInterval(of: .year, for: anchorMonth) else {
                return anchorMonth
            }
            return yearInterval.start
        }
    }

    var monthsInDisplayedYear: [Date] {
        let yearStart = startMonthForRange ?? calendar.startOfMonth(for: .now)
        return (0..<12).compactMap { offset in
            calendar.date(byAdding: .month, value: offset, to: yearStart)
        }
    }

    private func leadingPaddingDays(for firstDayOfMonth: Date) -> Int {
        let weekday = calendar.component(.weekday, from: firstDayOfMonth)
        return (weekday + 5) % 7
    }
}

internal extension Calendar {
    func startOfMonth(for date: Date) -> Date {
        guard let interval = dateInterval(of: .month, for: date) else {
            return startOfDay(for: date)
        }

        return interval.start
    }
}
