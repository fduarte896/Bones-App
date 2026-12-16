import SwiftUI
import SwiftData

/// La pantalla principal: todo lo importante de una mascota, sin tocar nada.
struct PetFichaView: View {
    let pet: Pet
    let pets: [Pet]
    let zoom: Namespace.ID
    /// Sube cada vez que se guarda algo; dispara la confirmación del botón.
    let savedCount: Int
    /// Con el iPhone Duo abierto: el historial va en el panel de al lado en vez de empujarse.
    let twoPanes: Bool
    /// El historial abierto.
    @Binding var selection: CareRoute?
    @Binding var sheet: RootSheet?
    let onSelect: (Pet) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isConfirming = false
    @State private var confirmationID = 0

    var body: some View {
        let summary = PetHealthSummary(pet: pet)
        let attention = summary.needingAttention

        List {
            if pets.count > 1 {
                Section {
                    PetPicker(pets: pets, selected: pet, onSelect: onSelect)
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                }
                .listSectionSpacing(.compact)
            }

            Section {
                PetInfoRow(pet: pet, onEdit: editPet)
            }

            if !attention.isEmpty {
                Section("Pendiente") {
                    ForEach(attention) { item in
                        AttentionRow(item: item) { register(fulfilling: item) }
                    }
                }
            }

            Section("Desparasitación") {
                ForEach(DewormingKind.allCases) { kind in
                    DewormingLink(pet: pet, kind: kind, summary: summary,
                                  selection: $selection, twoPanes: twoPanes, zoom: zoom) {
                        register(.init(pet: pet, kind: .deworming, dewormingKind: kind))
                    }
                }
            }

            Section("Vacunas") {
                ForEach(summary.vaccines) { item in
                    CareRouteLink(route: .care(petID: pet.id, kind: item.kind),
                                  selection: $selection, twoPanes: twoPanes, zoom: zoom) {
                        VaccineRow(item: item)
                    }
                }
                Button("Añadir vacuna", systemImage: "plus", action: addVaccine)
            }

            Section("Peso") {
                if let weight = summary.weight {
                    CareRouteLink(route: .weight(petID: pet.id),
                                  selection: $selection, twoPanes: twoPanes, zoom: zoom) {
                        WeightRow(summary: weight)
                    }
                } else {
                    Button("Registrar peso", systemImage: "plus", action: addWeight)
                }
            }
        }
        .contentMargins(.bottom, 72, for: .scrollContent)
        .animation(reduceMotion ? nil : Theme.contentChange, value: attention)
        .navigationTitle(pet.name)
        .toolbar {
            // La única columna vertical de botones queda del lado del historial;
            // con dos paneles, el menú de la ficha se queda en su barra.
            if #available(iOS 27.1, *) {
                moreMenu.axisBehavior(twoPanes ? .horizontalOnly : .automatic)
            } else {
                moreMenu
            }
        }
        .safeAreaInset(edge: .bottom) {
            RegisterButton(isConfirming: isConfirming, action: registerAnything)
        }
        .leadingPane(twoPanes)
        .onChange(of: savedCount, confirmSave)
        .task(id: confirmationID) {
            guard isConfirming else { return }
            try? await Task.sleep(for: .seconds(1.8))
            guard !Task.isCancelled else { return }
            isConfirming = false
        }
    }

    @ToolbarContentBuilder
    private var moreMenu: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Menu("Más", systemImage: "ellipsis") {
                Button("Editar a \(pet.name)", systemImage: "pencil", action: editPet)
                Button("Añadir mascota", systemImage: "plus", action: addPet)
                Divider()
                Button("Ajustes", systemImage: "gearshape", action: openSettings)
            }
        }
    }

    private func confirmSave() {
        isConfirming = true
        confirmationID += 1
        AccessibilityNotification.Announcement("Registrado").post()
    }

    private func register(_ request: RecordRequest) {
        sheet = .record(request)
    }

    private func register(fulfilling item: CareItem) {
        register(.fulfilling(item, for: pet))
    }

    private func registerAnything() {
        register(.init(pet: pet, kind: .deworming))
    }

    private func addVaccine() {
        register(.init(pet: pet, kind: .vaccine))
    }

    private func addWeight() {
        register(.init(pet: pet, kind: .weight))
    }

    private func editPet() {
        sheet = .editPet(pet)
    }

    private func addPet() {
        sheet = .newPet
    }

    private func openSettings() {
        sheet = .settings
    }
}
