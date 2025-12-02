//
//  PetDetailView.swift
//  Bones
//

import SwiftUI
import SwiftData

struct PetDetailView: View {
    @Environment(\.modelContext) private var context
    let pet: Pet
    
    @State private var selectedTab: Int = 0
    
    var body: some View {
        VStack {
            // Selector de pestañas (o puedes usar TabView si prefieres swipe horizontal)
            Picker("Sección", selection: $selectedTab) {
                Text("Resumen").tag(0)
                Text("Carnet de vacunación").tag(1)
                Text("Eventos").tag(2)
            }
            .pickerStyle(.segmented)
            .padding([.top, .horizontal])
            
            // Contenido de cada sección
            TabView(selection: $selectedTab) {
                // 1. Resumen
                PetSummaryView(pet: pet)
                    .tag(0)
                
                // 2. Carnet de vacunación
                VaccinationCardView(pet: pet)
                    .tag(1)
                
                // 3. Lista de eventos
                PetEventsListView(pet: pet)
                    .tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
        }
        .navigationTitle(pet.name)
    }
}

// --- Las otras sub-vistas siguen igual (puedes tenerlas ya implementadas) ---
// struct PetSummaryView: View { ... }
// struct PetEventsListView: View { ... }
// Aquí va la VaccinationCardView mostrada antes

// Pega aquí la VaccinationCardView y helpers del ejemplo anterior
// (O si prefieres, extráela en su propio archivo y solo llama VaccinationCardView(pet: pet))

