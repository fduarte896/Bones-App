//
//  WidgetDataStore.swift
//  BonesWidget
//

import Foundation

nonisolated enum WidgetConstants {
    static let appGroupID = "group.Felipeduarte.bones"
    static let payloadKey = "widget.payload.v1"
    static let maxEventsPerPet = 5
}

nonisolated struct WidgetPetSummary: Codable, Hashable, Identifiable {
    let id: String
    let name: String
}

nonisolated struct WidgetEventSummary: Codable, Hashable, Identifiable {
    let id: String
    let title: String
    let type: String
    let date: Date
}

nonisolated struct WidgetPayload: Codable, Hashable {
    let pets: [WidgetPetSummary]
    let eventsByPetID: [String: [WidgetEventSummary]]
    let generatedAt: Date
}

nonisolated enum WidgetStore {
    static func load() -> WidgetPayload? {
        guard let defaults = UserDefaults(suiteName: WidgetConstants.appGroupID),
              let data = defaults.data(forKey: WidgetConstants.payloadKey) else {
            return nil
        }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try? decoder.decode(WidgetPayload.self, from: data)
    }
}
