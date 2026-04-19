import SwiftUI

// MARK: - MonthCalendarView (kept for compatibility)

struct MonthCalendarView: View {
    let monthStart: Date
    let weekdaySymbols: [String]
    let days: [Date?]
    let moodForDate: (Date?) -> MoodType?
    let isToday: (Date?) -> Bool
    let isSelected: (Date?) -> Bool
    let onSelectDate: (Date?) -> Void

    var body: some View {
        CalendarGridView(
            weekdaySymbols: weekdaySymbols,
            days: days,
            moodForDate: moodForDate,
            isToday: isToday,
            isSelected: isSelected,
            onSelectDate: onSelectDate
        )
    }
}

// MARK: - CalendarGridView

struct CalendarGridView: View {
    let weekdaySymbols: [String]
    let days: [Date?]
    let moodForDate: (Date?) -> MoodType?
    let isToday: (Date?) -> Bool
    let isSelected: (Date?) -> Bool
    let onSelectDate: (Date?) -> Void

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)

    var body: some View {
        GeometryReader { geometry in
            let cellSize = geometry.size.width / 7

            LazyVGrid(columns: columns, spacing: 4) {
                ForEach(Array(days.enumerated()), id: \.offset) { _, date in
                    CalendarDayCell(
                        date: date,
                        mood: moodForDate(date),
                        isToday: isToday(date),
                        isSelected: isSelected(date),
                        size: cellSize,
                        onTap: { onSelectDate(date) }
                    )
                }
            }
        }
        .frame(minHeight: cellGridHeight)
    }

    private var cellGridHeight: CGFloat {
        let rowCount = max(1, Int(ceil(Double(days.count) / 7.0)))
        // each cell: ~40 pt circle + 4 pt row gap
        return CGFloat(rowCount) * 44 + CGFloat(max(0, rowCount - 1)) * 4
    }
}

// MARK: - CalendarDayCell

private struct CalendarDayCell: View {
    let date: Date?
    let mood: MoodType?
    let isToday: Bool
    let isSelected: Bool
    let size: CGFloat
    let onTap: () -> Void

    private var circleSize: CGFloat { min(size * 0.72, 38) }

    var body: some View {
        Button(action: onTap) {
            ZStack {
                Circle()
                    .fill(circleFill)
                    .frame(width: circleSize, height: circleSize)

                if let date {
                    Text(date.formatted(.dateTime.day()))
                        .font(.system(size: 17, weight: isToday ? .bold : .regular))
                        .foregroundStyle(numberColor)
                        .minimumScaleFactor(0.7)
                }
            }
            .frame(width: size, height: circleSize)
            .opacity(date == nil ? 0 : 1)
        }
        .buttonStyle(.plain)
        .disabled(date == nil)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
    }

    // MARK: Appearance helpers

    private var circleFill: Color {
        if isToday    { return mood?.color ?? .red }
        if mood != nil { return mood!.color }
        if isSelected { return Color(.systemGray4) }
        return .clear
    }

    private var numberColor: Color {
        if isToday || mood != nil { return .white }
        return .primary
    }

    private var accessibilityText: String {
        guard let date else { return "Empty day" }
        if let mood {
            return "\(date.formatted(date: .abbreviated, time: .omitted)), mood \(mood.title)"
        }
        return "\(date.formatted(date: .abbreviated, time: .omitted)), no mood entry"
    }
}
