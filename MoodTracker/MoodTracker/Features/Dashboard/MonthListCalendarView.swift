import SwiftUI

// MARK: - Sticky Weekday Header (iPhone Calendar style)

private struct WeekdayHeader: View {
    let weekdaySymbols: [String]
    let month: Date

    var body: some View {
        VStack(spacing: 0) {
            // Month + year – matches iPhone Calendar nav condensed title
            HStack {
                Text(month.formatted(.dateTime.month(.wide).year()))
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .animation(.easeInOut(duration: 0.15), value: month)
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 4)

            // Weekday strip – same compact style as iPhone Calendar
            HStack(spacing: 0) {
                ForEach(weekdaySymbols, id: \.self) { symbol in
                    Text(symbol)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal, 4)
            .padding(.bottom, 6)

            // Hairline separator
            Divider()
        }
        .background(.ultraThinMaterial)
    }
}

// MARK: - Month Row

private struct MonthRow: View {
    let monthStart: Date
    let weekdaySymbols: [String]
    let days: [Date?]
    let moodForDate: (Date?) -> MoodType?
    let isToday: (Date?) -> Bool
    let isSelected: (Date?) -> Bool
    let onDateTap: (Date?) -> Void
    let namespace: Namespace.ID
    let onAppearCallback: (Date) -> Void

    var body: some View {
        // Grid only — month label lives in the sticky header above
        CalendarGridView(
            weekdaySymbols: weekdaySymbols,
            days: days,
            moodForDate: moodForDate,
            isToday: isToday,
            isSelected: isSelected,
            onSelectDate: onDateTap
        )
        .matchedGeometryEffect(id: monthStart, in: namespace, isSource: false)
        .onAppear { onAppearCallback(monthStart) }
    }
}

// MARK: - MonthListCalendarView

struct MonthListCalendarView: View {
    @ObservedObject var viewModel: DashboardViewModel
    var namespace: Namespace.ID
    let onDateTap: (Date?) -> Void

    private var months: [Date] {
        let today = Calendar.current.startOfMonth(for: .now)
        return (-3...3).compactMap {
            Calendar.current.date(byAdding: .month, value: $0, to: today)
        }
    }

    private var todayMonth: Date { Calendar.current.startOfMonth(for: .now) }

    @State private var visibleMonth: Date = Calendar.current.startOfMonth(for: .now)

    var body: some View {
        VStack(spacing: 0) {
            // ── Sticky weekday header ──
            WeekdayHeader(
                weekdaySymbols: viewModel.weekdaySymbols,
                month: visibleMonth
            )

            // ── Scrollable month list ──
            ScrollViewReader { proxy in
                ScrollView(.vertical, showsIndicators: false) {
                    LazyVStack(spacing: 24) {
                        ForEach(months, id: \.self) { month in
                            VStack(alignment: .leading, spacing: 6) {
                                // Per-month label inside the scroll (secondary, smaller)
                                Text(month.formatted(.dateTime.month(.wide).year()))
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.secondary)
                                    .padding(.horizontal, 16)

                                MonthRow(
                                    monthStart: month,
                                    weekdaySymbols: viewModel.weekdaySymbols,
                                    days: viewModel.days(for: month),
                                    moodForDate: viewModel.moodType(for:),
                                    isToday: viewModel.isToday(_:),
                                    isSelected: viewModel.isSelected(_:),
                                    onDateTap: onDateTap,
                                    namespace: namespace,
                                    onAppearCallback: { appeared in
                                        withAnimation(.easeInOut(duration: 0.15)) {
                                            visibleMonth = appeared
                                        }
                                    }
                                )
                                .padding(.horizontal, 4)
                            }
                            .id(month)
                        }
                    }
                    .padding(.top, 12)
                    .padding(.bottom, 40)
                }
                .onAppear {
                    DispatchQueue.main.async {
                        proxy.scrollTo(todayMonth, anchor: .top)
                    }
                }
                .onChange(of: viewModel.displayedMonth) { _, _ in
                    DispatchQueue.main.async {
                        proxy.scrollTo(todayMonth, anchor: .top)
                    }
                }
            }
        }
    }
}
