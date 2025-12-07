//
//  DiceRoll.swift
//  DiceSetRoller
//
//  Created on 2025-12-06
//

import Foundation

struct DiceRoll: Identifiable {
    let id: UUID
    let diceType: DiceType
    let value: Int
    let meaning: String
    let timestamp: Date

    init(id: UUID = UUID(), diceType: DiceType, value: Int, meaning: String, timestamp: Date = Date()) {
        self.id = id
        self.diceType = diceType
        self.value = value
        self.meaning = meaning
        self.timestamp = timestamp
    }
}
