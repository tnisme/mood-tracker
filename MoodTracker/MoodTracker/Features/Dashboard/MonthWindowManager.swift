import Foundation
internal import Combine

/// Manages a small sliding window of months around the currently visible month.
/// Appends/prepends months on demand and trims far-away months to keep memory lean.
@MainActor
final class MonthWindowManager: ObservableObject {
    @Published private(set) var months: [Date] = []

    private let calendar: Calendar
    private let windowSize: Int = 5     // initial half-size each direction
    private let maxMonths: Int = 15     // trim when exceeding this
    private let loadChunk: Int = 3      // how many months to add each load

    init(calendar: Calendar = .current) {
        self.calendar = calendar
    }

    func reset(around date: Date) {
        let anchor = calendar.startOfMonth(for: date)
        months = offsets(-windowSize...windowSize, from: anchor)
    }

    // Call when user scrolls near the first visible month.
    func prependIfNeeded(visibleMonth: Date, threshold: Int = 2) {
        guard let index = months.firstIndex(of: visibleMonth),
              index < threshold,
              let first = months.first else { return }

        let newMonths = offsets(-loadChunk..<0, from: first)
        // Insert without duplicates
        let unique = newMonths.filter { !months.contains($0) }
        guard !unique.isEmpty else { return }
        months.insert(contentsOf: unique, at: 0)
        trimTail()
    }

    // Call when user scrolls near the last visible month.
    func appendIfNeeded(visibleMonth: Date, threshold: Int = 2) {
        guard let index = months.firstIndex(of: visibleMonth),
              index >= months.count - threshold,
              let last = months.last else { return }

        let newMonths = offsets(1...loadChunk, from: last)
        let unique = newMonths.filter { !months.contains($0) }
        guard !unique.isEmpty else { return }
        months.append(contentsOf: unique)
        trimHead()
    }

    // MARK: - Private helpers

    private func offsets(_ range: some Sequence<Int>, from anchor: Date) -> [Date] {
        range.compactMap { calendar.date(byAdding: .month, value: $0, to: anchor) }
    }

    private func trimTail() {
        guard months.count > maxMonths else { return }
        months = Array(months.prefix(maxMonths))
    }

    private func trimHead() {
        guard months.count > maxMonths else { return }
        months = Array(months.suffix(maxMonths))
    }
}
