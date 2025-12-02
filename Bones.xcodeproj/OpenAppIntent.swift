// OpenAppIntent.swift
import AppIntents

struct OpenAppIntent: AppIntent {
    static var title: LocalizedStringResource = "Abrir Bones"
    
    init() {}
    
    func perform() async throws -> some IntentResult {
        .result(opening: .app)
    }
}
