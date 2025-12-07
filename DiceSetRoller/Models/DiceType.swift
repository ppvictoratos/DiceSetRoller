//
//  DiceType.swift
//  DiceSetRoller
//
//  Created on 2025-12-06
//

import Foundation

enum DiceType: String, Codable, CaseIterable, Identifiable {
    case d4
    case d6
    case d8
    case d10
    case d12
    case d20

    var id: String { rawValue }

    var sides: Int {
        switch self {
        case .d4: return 4
        case .d6: return 6
        case .d8: return 8
        case .d10: return 10
        case .d12: return 12
        case .d20: return 20
        }
    }

    var displayName: String {
        rawValue.uppercased()
    }

    var iconName: String {
        switch self {
        case .d4: return "triangle"
        case .d6: return "die.face.6"
        case .d8: return "diamond"
        case .d10: return "pentagon"
        case .d12: return "seal.fill"
        case .d20: return "hexagon"
        }
    }
}
