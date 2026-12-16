import SwiftUI

/// Dónde van dos paneles lado a lado en el iPhone Duo abierto.
///
/// Los paneles se juntan en la bisagra, que iOS 27.1 informa como una región
/// reservada `.division`. Se lee aunque esté inactiva (la pantalla plana), así los
/// paneles no saltan al plegar el dispositivo. Sin bisagra no hay dos paneles: en
/// cualquier otro iPhone la app sigue siendo una sola pila.
nonisolated struct PaneMetrics: Equatable, Sendable {
    /// El panel más estrecho por el que vale la pena dividir.
    static let minimumPaneWidth: CGFloat = 300

    var width: CGFloat = 0
    /// La bisagra, medida desde el borde izquierdo del contenedor; `nil` si no hay
    /// una vertical que lo cruce.
    var foldOffset: CGFloat?

    /// La bisagra, si deja sitio para un panel a cada lado.
    var splitOffset: CGFloat? {
        guard let foldOffset,
              foldOffset >= Self.minimumPaneWidth,
              width - foldOffset >= Self.minimumPaneWidth else { return nil }
        return foldOffset
    }

    init() {}

    /// `proxy` es el contenedor a todo lo ancho donde viven los paneles.
    init(_ proxy: GeometryProxy) {
        let frame = proxy.frame(in: .global)
        width = frame.width
        if #available(iOS 27.1, *),
           let division = proxy.reservedRegions(kind: .division, options: .includeInactive)
               .first(where: { $0.frame.height > $0.frame.width }) {
            // La región viene en coordenadas de la ventana.
            foldOffset = division.frame.midX - frame.minX
        }
    }
}

/// Dos paneles, uno a cada lado de la bisagra. A cada uno se le propone exactamente
/// su lado y se fija a su borde izquierdo, así un contenido que pida más ancho no
/// puede empujar al otro panel ni sacar el par de la bisagra.
struct HingeSplit: Layout {
    var fold: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        proposal.replacingUnspecifiedDimensions()
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard subviews.count == 2 else { return }
        let left = min(max(fold, 0), bounds.width)
        subviews[0].place(at: bounds.origin, anchor: .topLeading,
                          proposal: ProposedViewSize(width: left, height: bounds.height))
        subviews[1].place(at: CGPoint(x: bounds.minX + left, y: bounds.minY), anchor: .topLeading,
                          proposal: ProposedViewSize(width: bounds.width - left, height: bounds.height))
    }
}

extension View {
    /// Para las pantallas del panel izquierdo: les llega el margen de la columna de
    /// estado aunque esté al otro lado de la bisagra. Puesto en la `NavigationStack`
    /// no tiene efecto; va en cada pantalla.
    func leadingPane(_ isLeadingPane: Bool = true) -> some View {
        ignoresSafeArea(.container, edges: isLeadingPane ? .trailing : [])
    }
}
