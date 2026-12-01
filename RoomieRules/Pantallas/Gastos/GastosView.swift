import SwiftUI

/// Pestaña Gastos: historial de gastos y "Quién le debe a quién", con el botón flotante
/// que abre el formulario "Nuevo gasto". Al guardar un gasto las deudas se recalculan solas.
struct GastosView: View {
    @StateObject private var viewModel: GastosViewModel
    @EnvironmentObject private var navegacion: Navegacion

    init(store: HogarStore) {
        _viewModel = StateObject(wrappedValue: GastosViewModel(store: store))
    }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            contenido
            BotonFlotante(simbolo: "plus", etiqueta: "Nuevo gasto") {
                viewModel.mostrandoFormulario = true
            }
            .padding(.trailing, Tema.margen)
            .padding(.bottom, Tema.margen)
        }
        .sinBarraDeNavegacion()
        .sheet(isPresented: $viewModel.mostrandoFormulario) {
            NuevoGastoView(store: viewModel.store, alGuardar: viewModel.gastoRegistrado)
                .environmentObject(viewModel.store)
        }
        .aviso($viewModel.aviso)
    }

    /// Encabezado, selector de sección y la sección elegida.
    private var contenido: some View {
        PantallaDesplazable {
            EncabezadoPantalla(subtitulo: viewModel.subtitulo, titulo: "Gastos")
            SelectorSegmentado(opciones: SeccionGastos.allCases, seleccion: $navegacion.seccionGastos) { seccion in
                seccion.titulo
            }
            seccionElegida
            // Espacio libre al final (24 de separación + 56) para que el botón flotante
            // no tape la última tarjeta.
            Color.clear
                .frame(height: 56)
                .accessibilityHidden(true)
        }
    }

    /// La sección que eligió el selector. La elección vive en `Navegacion` porque Inicio
    /// puede mandar directo a "Quién le debe a quién".
    @ViewBuilder
    private var seccionElegida: some View {
        switch navegacion.seccionGastos {
        case .historial:
            GastosHistorialView(gastos: viewModel.gastos)
        case .deudas:
            GastosDeudasView(transferencias: viewModel.transferencias,
                             resumen: viewModel.resumenDeudas,
                             balances: viewModel.balances,
                             alSaldar: viewModel.liquidar)
        }
    }
}

#Preview {
    let store = HogarStore.deEjemplo()
    return NavigationStack {
        GastosView(store: store)
    }
    .environmentObject(store)
    .environmentObject(Navegacion())
}
