import Foundation

extension Calendar {
    func dayBounds(for date: Date) -> DateInterval {
        let start = startOfDay(for: date)
        let end = self.date(byAdding: .day, value: 1, to: start) ?? start.addingTimeInterval(86_400)
        return DateInterval(start: start, end: end)
    }
}

extension Date {
    func formattedMoodDate() -> String {
        formatted(date: .abbreviated, time: .omitted)
    }
}
