import Foundation

enum TimeRange: String, CaseIterable, Identifiable {
    case month = "Month"
    case year = "Year"

    var id: String { rawValue }

    var monthCount: Int {
        switch self {
        case .month:
            return 1
        case .year:
            return 12
        }
    }
}
