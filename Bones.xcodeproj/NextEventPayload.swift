// NextEventPayload.swift
import Foundation

public struct NextEventPayload: Codable, Equatable, Sendable {
    public enum Kind: String, Codable {
        case medication, vaccine, deworming, grooming
    }
    public var id: UUID
    public var kind: Kind
    public var title: String
    public var petName: String
    public var date: Date
    // Sugerimos un SF Symbol a mostrar
    public var symbolName: String
    
    public init(id: UUID, kind: Kind, title: String, petName: String, date: Date, symbolName: String) {
        self.id = id
        self.kind = kind
        self.title = title
        self.petName = petName
        self.date = date
        self.symbolName = symbolName
    }
}

public enum NextEventStore {
    public static let defaultsKey = "nextEvent.payload"
    
    public static func save(_ payload: NextEventPayload?, appGroupID: String) {
        guard let ud = UserDefaults(suiteName: appGroupID) else { return }
        if let payload {
            let data = try? JSONEncoder().encode(payload)
            ud.set(data, forKey: defaultsKey)
        } else {
            ud.removeObject(forKey: defaultsKey)
        }
        ud.synchronize()
    }
    
    public static func load(appGroupID: String) -> NextEventPayload? {
        guard let ud = UserDefaults(suiteName: appGroupID),
              let data = ud.data(forKey: defaultsKey),
              let payload = try? JSONDecoder().decode(NextEventPayload.self, from: data) else {
            return nil
        }
        return payload
    }
}
