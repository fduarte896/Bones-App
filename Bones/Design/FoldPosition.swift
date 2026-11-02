import SwiftUI

extension View {
    /// Avisa en qué `x` cruza esta vista un pliegue vertical, como el del iPhone Duo
    /// abierto en horizontal, o `nil` si no lo cruza ninguno.
    ///
    /// Se usa la región de división aunque esté inactiva (la pantalla plana): así las
    /// columnas se parten en la bisagra siempre, y no saltan al plegar el dispositivo.
    func onFoldPositionChange(_ action: @escaping (CGFloat?) -> Void) -> some View {
        onGeometryChange(for: CGFloat?.self) { proxy in
            guard #available(iOS 27.1, *) else { return nil }
            return proxy.reservedRegions(kind: .division, options: .includeInactive)
                .first { region in
                    region.frame.width <= region.frame.height
                        && region.frame.minX > 0
                        && region.frame.maxX < proxy.size.width
                }
                .map(\.frame.midX)
        } action: { position in
            action(position)
        }
    }
}
