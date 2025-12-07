//
//  DiceManager.swift
//  DiceSetRoller
//
//  Created on 2025-12-06
//

import Foundation
import SwiftUI

@MainActor
class DiceManager: ObservableObject {
    @Published var allSets: [DiceSet] = []
    @Published var activeSets: [DiceType: DiceSet] = [:]
    @Published var currentRoll: DiceRoll?
    @Published var currentRolls: [DiceRoll] = []
    @Published var showRollResult: Bool = false
    @Published var showMultiRollResult: Bool = false

    private let storage = StorageService()
    let haptic = UIImpactFeedbackGenerator(style: .medium)

    init() {
        loadSets()
        createDefaultSetsIfNeeded()
        loadActiveSets()
        haptic.prepare()
    }

    func loadSets() {
        allSets = storage.loadSets()
    }

    func createDefaultSetsIfNeeded() {
        let hasDefaultsKey = "hasCreatedDefaultSets"
        guard !UserDefaults.standard.bool(forKey: hasDefaultsKey) else { return }

        for diceType in DiceType.allCases {
            let defaultSet = DiceSet.createNumbersSet(for: diceType)
            allSets.append(defaultSet)
        }
        storage.saveSets(allSets)
        UserDefaults.standard.set(true, forKey: hasDefaultsKey)
    }

    func loadActiveSets() {
        for diceType in DiceType.allCases {
            if let setId = storage.loadActiveSetId(for: diceType) {
                activeSets[diceType] = allSets.first { $0.id == setId }
            } else if let defaultSet = allSets.first(where: { $0.diceType == diceType }) {
                setActiveSet(defaultSet, for: diceType)
            }
        }
    }

    func addSet(_ set: DiceSet) {
        allSets.append(set)
        storage.saveSets(allSets)

        if activeSets[set.diceType] == nil {
            setActiveSet(set, for: set.diceType)
        }
    }

    func updateSet(_ set: DiceSet) {
        if let index = allSets.firstIndex(where: { $0.id == set.id }) {
            allSets[index] = set
            storage.saveSets(allSets)

            if activeSets[set.diceType]?.id == set.id {
                activeSets[set.diceType] = set
            }
        }
    }

    func deleteSet(_ set: DiceSet) {
        allSets.removeAll { $0.id == set.id }
        storage.saveSets(allSets)

        if activeSets[set.diceType]?.id == set.id {
            activeSets[set.diceType] = nil
            storage.saveActiveSet(nil, for: set.diceType)
        }
    }

    func setActiveSet(_ set: DiceSet?, for diceType: DiceType) {
        activeSets[diceType] = set
        storage.saveActiveSet(set?.id, for: diceType)
    }

    func getSets(for diceType: DiceType) -> [DiceSet] {
        allSets.filter { $0.diceType == diceType }
    }

    func roll(_ diceType: DiceType) {
        guard let activeSet = activeSets[diceType] else { return }

        let value = Int.random(in: 1...diceType.sides)
        let meaning = activeSet.meaning(for: value)

        currentRoll = DiceRoll(diceType: diceType, value: value, meaning: meaning)

        withAnimation(.easeOut(duration: 0.2)) {
            showRollResult = true
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 5) { [weak self] in
            withAnimation(.easeOut(duration: 0.3)) {
                self?.showRollResult = false
            }
        }
    }

    func rollAll() {
        var rolls: [DiceRoll] = []

        for diceType in DiceType.allCases {
            guard let activeSet = activeSets[diceType] else { continue }
            let value = Int.random(in: 1...diceType.sides)
            let meaning = activeSet.meaning(for: value)
            rolls.append(DiceRoll(diceType: diceType, value: value, meaning: meaning))
        }

        currentRolls = rolls

        haptic.impactOccurred()
        haptic.prepare()

        withAnimation(.easeOut(duration: 0.2)) {
            showMultiRollResult = true
        }
    }

    func dismissRollResult() {
        withAnimation {
            showRollResult = false
        }
    }

    func dismissMultiRollResult() {
        withAnimation {
            showMultiRollResult = false
        }
    }
}
