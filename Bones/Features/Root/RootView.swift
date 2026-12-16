import SwiftUI
import SwiftData

struct RootView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.horizontalSizeClass) private var sizeClass
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \Pet.name) private var pets: [Pet]
    @AppStorage(AppStorageKey.selectedPetID) private var selectedPetID = ""

    /// El historial abierto: empujado sobre la ficha o, con el iPhone Duo abierto,
    /// en el panel de al lado. `nil` es estar solo en la ficha.
    @State private var route: CareRoute?
    /// Si la ruta la eligió la app al haber sitio para dos paneles, y no la persona.
    @State private var isRouteAutomatic = false
    @State private var panes = PaneMetrics()
    @State private var sheet: RootSheet?
    @State private var savedCount = 0
    @Namespace private var zoom

    private var selectedPet: Pet? {
        pets.first { $0.id.uuidString == selectedPetID } ?? pets.first
    }

    /// Dónde partir la pantalla en dos paneles, o `nil` si va una sola pila.
    private var splitOffset: CGFloat? {
        sizeClass == .regular ? panes.splitOffset : nil
    }

    /// Lo que toca la persona en la ficha deja de ser una elección automática.
    private var chosenRoute: Binding<CareRoute?> {
        Binding {
            route
        } set: { newRoute in
            route = newRoute
            isRouteAutomatic = false
        }
    }

    /// La misma ruta, vista como la pila de navegación de una sola columna.
    private var path: Binding<[CareRoute]> {
        Binding {
            route.map { [$0] } ?? []
        } set: { newPath in
            chosenRoute.wrappedValue = newPath.last
        }
    }

    var body: some View {
        Group {
            if let pet = selectedPet {
                if let splitOffset {
                    HingeSplit(fold: splitOffset) {
                        NavigationStack {
                            ficha(for: pet, twoPanes: true)
                        }
                        NavigationStack {
                            detail
                        }
                        .id(route)
                    }
                    .overlay(alignment: .topLeading) {
                        Rectangle()
                            .fill(.separator)
                            .frame(width: 1)
                            .offset(x: splitOffset)
                            .ignoresSafeArea()
                            .allowsHitTesting(false)
                    }
                    .transition(.opacity)
                } else {
                    NavigationStack(path: path) {
                        ficha(for: pet, twoPanes: false)
                            .navigationDestination(for: CareRoute.self) { route in
                                CareRouteDestination(route: route, pets: pets, zoom: zoom, onSaved: didSave)
                            }
                    }
                    .transition(.opacity)
                }
            } else {
                WelcomeView(fold: splitOffset, onAddPet: addPet)
                    .transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .animation(Theme.contentChange, value: selectedPet == nil)
        .onGeometryChange(for: PaneMetrics.self) { proxy in
            PaneMetrics(proxy)
        } action: { metrics in
            panes = metrics
        }
        .sheet(item: $sheet) { sheet in
            switch sheet {
            case .record(let request):
                RecordSheet(request: request, onSaved: didSave)
            case .newPet:
                PetFormSheet(pet: nil, onSaved: select)
            case .editPet(let pet):
                PetFormSheet(pet: pet, onSaved: select)
            case .settings:
                SettingsView()
            }
        }
        .sensoryFeedback(.success, trigger: savedCount)
        .sensoryFeedback(.selection, trigger: selectedPet?.id)
        .onOpenURL(perform: open)
        .task {
            DataSync.afterChange(in: context)
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { DataSync.afterChange(in: context) }
        }
        .onChange(of: splitOffset != nil, initial: true) { syncRoute() }
        .onChange(of: selectedPet?.id) { syncRoute() }
        .onChange(of: pets.map(\.id)) { syncRoute() }
    }

    private func ficha(for pet: Pet, twoPanes: Bool) -> some View {
        PetFichaView(pet: pet, pets: pets, zoom: zoom, savedCount: savedCount, twoPanes: twoPanes,
                     selection: chosenRoute, sheet: $sheet, onSelect: select)
    }

    @ViewBuilder
    private var detail: some View {
        if let route {
            CareRouteDestination(route: route, pets: pets, zoom: zoom, onSaved: didSave)
        } else {
            ContentUnavailableView("Elige algo de la ficha", systemImage: "list.bullet.rectangle",
                                   description: Text("Su historial aparecerá aquí."))
        }
    }

    /// Mantiene el historial abierto coherente con la mascota y con el espacio disponible.
    ///
    /// Con dos paneles el segundo nunca queda vacío: se abre lo más urgente. Al cerrar
    /// el Duo, una ruta elegida por la app se descarta para volver a la ficha; una
    /// elegida por la persona se conserva, como hace el sistema con cualquier navegación.
    private func syncRoute() {
        guard let pet = selectedPet else {
            route = nil
            return
        }
        let isCurrent = route?.petID == pet.id
        if splitOffset != nil {
            guard !isCurrent else { return }
            route = Self.featuredRoute(for: pet)
            isRouteAutomatic = true
        } else if !isCurrent || isRouteAutomatic {
            route = nil
            isRouteAutomatic = false
        }
    }

    private static func featuredRoute(for pet: Pet) -> CareRoute? {
        let summary = PetHealthSummary(pet: pet)
        if let kind = summary.featured {
            return .care(petID: pet.id, kind: kind)
        }
        return summary.weight == nil ? nil : .weight(petID: pet.id)
    }

    private func addPet() {
        sheet = .newPet
    }

    private func select(_ pet: Pet) {
        guard selectedPetID != pet.id.uuidString else { return }
        // Con "Reducir movimiento" la ficha cambia sin que las filas se deslicen.
        withAnimation(reduceMotion ? nil : Theme.contentChange) {
            selectedPetID = pet.id.uuidString
        }
    }

    private func didSave() {
        savedCount += 1
        DataSync.afterChange(in: context)
    }

    /// El widget abre `bones://events?petId=…&action=add`.
    private func open(_ url: URL) {
        guard url.scheme == "bones" else { return }
        let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
        let petID = items.first { $0.name == "petId" }?.value
        guard let pet = pets.first(where: { $0.id.uuidString == petID }) ?? selectedPet else { return }

        if splitOffset == nil { route = nil }
        select(pet)
        if items.contains(where: { $0.name == "action" && $0.value == "add" }) {
            sheet = .record(RecordRequest(pet: pet, kind: .vaccine))
        }
    }
}

#Preview("Con mascotas") {
    RootView()
        .modelContainer(PreviewData.container())
        .environment(\.locale, BonesFormat.locale)
}

#Preview("Vacío") {
    RootView()
        .modelContainer(PreviewData.container(seeded: false))
}
