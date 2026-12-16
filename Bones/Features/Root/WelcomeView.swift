import SwiftUI

struct WelcomeView: View {
    /// Con el iPhone Duo abierto: dónde cae la bisagra, para no poner nada encima.
    var fold: CGFloat?
    let onAddPet: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var hasAppeared = false

    var body: some View {
        Group {
            if let fold {
                // La presentación a un lado de la bisagra; el botón al otro.
                HingeSplit(fold: fold) {
                    VStack(spacing: Theme.Spacing.section) {
                        icon
                        heading
                    }
                    .padding()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                    VStack(spacing: Theme.Spacing.section) {
                        features
                        addButton
                    }
                    .padding()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            } else {
                VStack(spacing: Theme.Spacing.section) {
                    Spacer()
                    icon
                    heading
                    features
                    Spacer()
                    addButton
                }
                .padding()
                .frame(maxWidth: .infinity)
            }
        }
        .onAppear(perform: appear)
    }

    private var icon: some View {
        Image(systemName: "pawprint.fill")
            .font(.largeTitle)
            .imageScale(.large)
            .foregroundStyle(.tint)
            .symbolEffect(.breathe, isActive: !reduceMotion)
            .accessibilityHidden(true)
            .staggeredAppear(index: 0, isVisible: hasAppeared)
    }

    private var heading: some View {
        VStack(spacing: Theme.Spacing.row) {
            Text("Bones")
                .font(.largeTitle)
                .bold()
            Text("Las vacunas y desparasitaciones de tu mascota, siempre a mano.")
                .font(.title3)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .staggeredAppear(index: 1, isVisible: hasAppeared)
    }

    private var features: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.row) {
            Label("Cuándo fue la última vez y con qué", systemImage: "clock.arrow.circlepath")
                .staggeredAppear(index: 2, isVisible: hasAppeared)
            Label("Cuándo toca de nuevo", systemImage: "calendar")
                .staggeredAppear(index: 3, isVisible: hasAppeared)
            Label("Un aviso antes de que se te pase", systemImage: "bell")
                .staggeredAppear(index: 4, isVisible: hasAppeared)
        }
        .foregroundStyle(.secondary)
    }

    private var addButton: some View {
        Button("Añadir mascota", systemImage: "plus", action: onAddPet)
            .buttonStyle(.glassProminent)
            .controlSize(.large)
            .staggeredAppear(index: 5, isVisible: hasAppeared)
    }

    private func appear() {
        hasAppeared = true
    }
}

#Preview {
    WelcomeView(onAddPet: {})
}
