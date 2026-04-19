import SwiftUI

enum MoodType: Int, CaseIterable, Identifiable {
    case veryBad = 1
    case bad = 2
    case neutral = 3
    case good = 4
    case great = 5

    var id: Int { rawValue }

    var rating: Int { rawValue }

    var color: Color {
        switch self {
        case .veryBad:
            return .red
        case .bad:
            return .orange
        case .neutral:
            return .yellow
        case .good:
            return .green.opacity(0.5)
        case .great:
            return .green
        }
    }

    var icon: String {
        switch self {
        case .veryBad:
            return "xmark.circle.fill"
        case .bad:
            return "cloud.fill"
        case .neutral:
            return "minus.circle.fill"
        case .good:
            return "sun.min.fill"
        case .great:
            return "face.smiling.fill"
        }
    }

    var title: String {
        switch self {
        case .veryBad:
            return "Very Bad"
        case .bad:
            return "Bad"
        case .neutral:
            return "Neutral"
        case .good:
            return "Good"
        case .great:
            return "Great"
        }
    }

    static func from(rating: Int) -> MoodType {
        MoodType(rawValue: rating) ?? .neutral
    }
}
