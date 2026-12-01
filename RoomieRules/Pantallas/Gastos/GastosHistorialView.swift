import SwiftUI

/// Sección "Historial": una tarjeta por gasto, del más reciente al más viejo
/// (incluye los pagos entre roomies). Tocar una tarjeta abre el detalle del gasto.
struct GastosHistorialView: View {
    /// Gastos ya ordenados por el ViewModel.
    let gastos: [Gasto]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if gastos.isEmpty {
                EstadoVacio(simbolo: "creditcard",
                            titulo: "Aún no hay gastos",
                            mensaje: "Toca + para registrar el primero.")
                    .tarjeta()
            } else {
                ForEach(gastos) { gasto in
                    NavigationLink {
                        GastoDetalleView(gastoID: gasto.id)
                    } label: {
                        GastosFila(gasto: gasto)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

#Preview {
    let store = HogarStore.deEjemplo()
    return NavigationStack {
        PantallaDesplazable {
            GastosHistorialView(gastos: store.gastosOrdenados)
        }
    }
    .environmentObject(store)
}
