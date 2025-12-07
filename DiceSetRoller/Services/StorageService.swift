//
//  StorageService.swift
//  DiceSetRoller
//
//  Created on 2025-12-06
//

import Foundation

class StorageService {
    private let setsKey = "dice_sets"
    private let activeSetKey = "active_set_"

    func saveSets(_ sets: [DiceSet]) {
        if let encoded = try? JSONEncoder().encode(sets) {
            UserDefaults.standard.set(encoded, forKey: setsKey)
        }
    }

    func loadSets() -> [DiceSet] {
        guard let data = UserDefaults.standard.data(forKey: setsKey),
              let sets = try? JSONDecoder().decode([DiceSet].self, from: data) else {
            return []
        }
        return sets
    }

    func saveActiveSet(_ setId: UUID?, for diceType: DiceType) {
        let key = activeSetKey + diceType.rawValue
        if let setId = setId {
            UserDefaults.standard.set(setId.uuidString, forKey: key)
        } else {
            UserDefaults.standard.removeObject(forKey: key)
        }
    }

    func loadActiveSetId(for diceType: DiceType) -> UUID? {
        let key = activeSetKey + diceType.rawValue
        guard let uuidString = UserDefaults.standard.string(forKey: key) else {
            return nil
        }
        return UUID(uuidString: uuidString)
    }
}
