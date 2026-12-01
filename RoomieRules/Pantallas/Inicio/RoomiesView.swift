import SwiftUI

/// Pantalla "Roomies" (se abre desde los avatares de Inicio): elegir con qué roomie ver la app
/// y los atajos de demostración.
struct RoomiesView: View {
    @EnvironmentObject private var store: HogarStore

    @State private var confirmandoRestablecer = false
    /// Texto del error si no se pudieron restablecer los datos de ejemplo.
    @State private var error: String?

    var body: some View {
        List {
            seccionRoomies
            seccionDemo
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Roomies")
        .navigationBarTitleDisplayMode(.inline)
        .alert("No se pudo restablecer", isPresented: hayError) {
            Button("Entendido", role: .cancel) {}
        } message: {
            Text(error ?? "")
        }
    }

    /// `true` mientras hay un error que mostrar; al cerrar la alerta se borra.
    private var hayError: Binding<Bool> {
        Binding(get: { error != nil }, set: { mostrar in
            if !mostrar {
                error = nil
            }
        })
    }

    private var seccionRoomies: some View {
        Section {
            ForEach(store.usuarios) { usuario in
                Button {
                    store.cambiarUsuarioActual(a: usuario.id)
                } label: {
                    filaRoomie(usuario)
                }
                .buttonStyle(.plain)
            }
        } header: {
            Text("Ver la app como")
        } footer: {
            Text("Esta versión simula a los roomies del depa en un solo teléfono. Cambia de roomie para ver sus tareas y su balance.")
        }
    }

    private func filaRoomie(_ usuario: Usuario) -> some View {
        HStack(spacing: 12) {
            AvatarView(usuario: usuario, tamano: 36)
            Text(usuario.nombre)
                .font(Tipografia.cuerpo)
                .foregroundStyle(Tema.tinta)
            Spacer()
            if store.esUsuarioActual(usuario.id) {
                Image(systemName: "checkmark")
                    .font(Tipografia.cuerpoFuerte)
                    .foregroundStyle(Tema.verde)
            }
        }
        .contentShape(Rectangle())
    }

    private var seccionDemo: some View {
        Section {
            Button {
                store.simularCambioDeSemana()
            } label: {
                Label("Simular cambio de semana", systemImage: "arrow.triangle.2.circlepath")
            }
            Button(role: .destructive) {
                confirmandoRestablecer = true
            } label: {
                Text("Restablecer datos de ejemplo")
            }
            .confirmationDialog("¿Restablecer los datos de ejemplo?",
                                isPresented: $confirmandoRestablecer,
                                titleVisibility: .visible) {
                Button("Restablecer", role: .destructive) {
                    restablecer()
                }
                Button("Cancelar", role: .cancel) {}
            } message: {
                Text("Se borrará todo lo que hayas hecho.")
            }
        } header: {
            Text("Demostración")
        } footer: {
            Text("Simular el cambio de semana rota las tareas como si ya fuera lunes.")
        }
    }

    private func restablecer() {
        do {
            try store.restablecerDatosDeEjemplo()
        } catch {
            self.error = error.localizedDescription
        }
    }
}

#Preview {
    NavigationStack {
        RoomiesView()
    }
    .environmentObject(HogarStore.deEjemplo())
}
