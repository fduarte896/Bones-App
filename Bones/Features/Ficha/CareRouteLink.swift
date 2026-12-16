import SwiftUI

/// Una fila de la ficha que abre un historial: lo empuja en la pila o, con dos
/// paneles, lo muestra en el otro y queda marcada.
struct CareRouteLink<Label: View>: View {
    let route: CareRoute
    @Binding var selection: CareRoute?
    let twoPanes: Bool
    let zoom: Namespace.ID
    @ViewBuilder var label: Label

    private var isSelected: Bool { selection == route }

    var body: some View {
        if twoPanes {
            Button(action: select) {
                label
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .listRowBackground(isSelected ? Color.accentColor.opacity(0.14) : nil)
            .accessibilityAddTraits(isSelected ? .isSelected : [])
        } else {
            NavigationLink(value: route) {
                label
            }
            .matchedTransitionSource(id: route, in: zoom)
        }
    }

    private func select() {
        selection = route
    }
}
