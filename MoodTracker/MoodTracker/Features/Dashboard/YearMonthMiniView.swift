import SwiftUI

struct YearMonthMiniView: View {
    let monthStart: Date
    let calendar: Calendar
    @ObservedObject var viewModel: DashboardViewModel

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 1), count: 7)

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            // Month name — left-aligned, current month in red
            Text(monthStart.formatted(.dateTime.month(.abbreviated)))
                .font(.caption.weight(.semibold))
                .foregroundStyle(isCurrentMonth ? .red : .primary)

            LazyVGrid(columns: columns, spacing: 1) {
                ForEach(Array(daysInMonth.enumerated()), id: \.offset) { _, date in
                    MiniDayCell(date: date, calendar: calendar, mood: viewModel.moodType(for: date))
                }
            }
        }
        .padding(10)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var isCurrentMonth: Bool {
        calendar.isDate(monthStart, equalTo: .now, toGranularity: .month)
    }

    private var daysInMonth: [Date?] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: monthStart) else {
            return []
        }
        let firstDay = monthInterval.start
        let leading = leadingPaddingDays(for: firstDay)
        var days = Array<Date?>(repeating: nil, count: leading)
        var current = firstDay
        while current < monthInterval.end {
            days.append(current)
            guard let next = calendar.date(byAdding: .day, value: 1, to: current) else { break }
            current = next
        }
        let trailing = (7 - (days.count % 7)) % 7
        days.append(contentsOf: Array<Date?>(repeating: nil, count: trailing))
        return days
    }

    private func leadingPaddingDays(for firstDayOfMonth: Date) -> Int {
        let weekday = calendar.component(.weekday, from: firstDayOfMonth)
        return (weekday + 5) % 7
    }
}

// MARK: - Mini Day Cell

private struct MiniDayCell: View {
    let date: Date?
    let calendar: Calendar
    let mood: MoodType?

    private var isToday: Bool {
        guard let date else { return false }
        return calendar.isDateInToday(date)
    }

    var body: some View {
        ZStack {
            // Circle background: red for today, mood color tinted for logged days
            Circle()
                .fill(cellFill)

            if let date {
                Text(date.formatted(.dateTime.day()))
                    .font(.system(size: 8, weight: isToday ? .bold : .regular))
                    .foregroundStyle(isToday ? .white : (mood != nil ? .primary : .secondary))
                    .minimumScaleFactor(0.5)
            }
        }
        .frame(height: 14)
        .opacity(date == nil ? 0 : 1)
    }

    private var cellFill: Color {
        if isToday  { return .red }
        if let mood { return mood.color }
        return .clear
    }
}
