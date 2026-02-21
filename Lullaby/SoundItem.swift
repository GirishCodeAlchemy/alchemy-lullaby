import Foundation

enum SoundKind: String, CaseIterable, Identifiable {
    case white = "White Noise"
    case pink = "Pink Noise"
    case brown = "Brown Noise"
    case softWhite = "Soft White"
    case rain = "Rain"

    var id: String { rawValue }

    var subtitle: String {
        switch self {
        case .white: return "Steady, even sound"
        case .pink: return "Softer, relaxing"
        case .brown: return "Deep, rumbling"
        case .softWhite: return "Gentle static"
        case .rain: return "Light rain"
        }
    }
}
