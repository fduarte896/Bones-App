//
//  BonesApp.swift
//  Bones
//
//  Created by Felipe Duarte on 10/07/25.
//

import SwiftUI
import SwiftData

@main
struct BonesApp: App {
    private let appGroupID = "group.Felipeduarte.bones"
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(for: [
                    Pet.self,
                    Medication.self,
                    Vaccine.self,
                    Deworming.self,
                    Grooming.self,
                    WeightEntry.self
                ])
                // Publica el “próximo evento” al aparecer y en cada cambio
                .syncNextEvent(appGroupID: appGroupID)
                .task {
                    await NotificationManager.shared.requestAuthorization()
                }
        }
    }
}
