import SwiftUI

/// Primera vista de la app: muestra "Cargando…" mientras se leen los datos, la app completa
/// cuando están listos, o una pantalla de error con "Reintentar" si algo falló.
struct VistaRaiz: View {
    @StateObject private var viewModel = RaizViewModel()
    /// En qué pestaña está la app. Vive aquí para no perderse si se reintenta la carga.
    @StateObject private var navegacion = Navegacion()

    var body: some View {
        Group {
            switch viewModel.fase {
            case .cargando:
                ProgressView("Cargando el depa…")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Tema.fondo.ignoresSafeArea())
            case .lista(let store):
                VistaPrincipal()
                    .environmentObject(store)
                    .environmentObject(navegacion)
            case .error(let mensaje):
                PantallaDeError(mensaje: mensaje, reintentar: viewModel.cargar)
            }
        }
        .task {
            if case .cargando = viewModel.fase {
                viewModel.cargar()
            }
        }
    }
}

/// Aviso de que no se pudieron leer los datos, con un botón para volver a intentarlo.
struct PantallaDeError: View {
    let mensaje: String
    let reintentar: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            EstadoVacio(simbolo: "exclamationmark.triangle",
                        titulo: "No se pudo abrir el depa",
                        mensaje: mensaje)
            Button("Reintentar", action: reintentar)
                .buttonStyle(EstiloBotonVerde())
        }
        .padding(Tema.margen)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Tema.fondo.ignoresSafeArea())
    }
}

#Preview("Error") {
    PantallaDeError(mensaje: "Los datos iniciales del depa están dañados.", reintentar: {})
}
