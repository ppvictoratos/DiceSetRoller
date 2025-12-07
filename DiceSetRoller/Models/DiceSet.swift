//
//  DiceSet.swift
//  DiceSetRoller
//
//  Created on 2025-12-06
//

import Foundation

struct DiceSet: Identifiable, Codable, Equatable {
    let id: UUID
    let name: String
    let diceType: DiceType
    let faceMeanings: [Int: String]
    let createdAt: Date

    init(id: UUID = UUID(), name: String, diceType: DiceType, faceMeanings: [Int: String], createdAt: Date = Date()) {
        self.id = id
        self.name = name
        self.diceType = diceType
        self.faceMeanings = faceMeanings
        self.createdAt = createdAt
    }

    func meaning(for face: Int) -> String {
        faceMeanings[face] ?? "Face \(face)"
    }

    static func createNumbersSet(for diceType: DiceType) -> DiceSet {
        var meanings: [Int: String] = [:]
        for i in 1...diceType.sides {
            meanings[i] = numberWord(for: i)
        }
        return DiceSet(name: "Numbers", diceType: diceType, faceMeanings: meanings)
    }

    private static func numberWord(for n: Int) -> String {
        let words = [
            1: "One", 2: "Two", 3: "Three", 4: "Four", 5: "Five",
            6: "Six", 7: "Seven", 8: "Eight", 9: "Nine", 10: "Ten",
            11: "Eleven", 12: "Twelve", 13: "Thirteen", 14: "Fourteen", 15: "Fifteen",
            16: "Sixteen", 17: "Seventeen", 18: "Eighteen", 19: "Nineteen", 20: "Twenty"
        ]
        return words[n] ?? "\(n)"
    }
}
