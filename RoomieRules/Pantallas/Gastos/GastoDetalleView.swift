import SwiftUI

/// Detalle de un gasto (se abre desde el historial): total, quién pagó, cuándo y cuánto
/// le toca a cada quien. Desde aquí también se puede eliminar.
struct GastoDetalleView: View {
    @EnvironmentObject private var store: HogarStore
    @Environment(\.dismiss) private var dismiss

    /// Se guarda el ID y no el gasto: así la pantalla siempre muestra la versión actual.
    let gastoID: UUID

    @State private var confirmandoEliminar = false

    var body: some View {
        Group {
            if let gasto = store.gasto(gastoID) {
                contenido(gasto)
            } else {
                EstadoVacio(simbolo: "creditcard", titulo: "Este gasto ya no existe",
                            mensaje: "Puede que alguien lo haya eliminado.")
                    .frame(maxHeight: .infinity)
                    .background(Tema.fondo.ignoresSafeArea())
            }
        }
        .navigationTitle("Gasto")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func contenido(_ gasto: Gasto) -> some View {
        PantallaDesplazable {
            encabezado(gasto)
            datos(gasto)
            if !gasto.esLiquidacion {
                partes(gasto)
            }
            Button("Eliminar", role: .destructive) {
                confirmandoEliminar = true
            }
            .buttonStyle(EstiloBotonContorno())
            .frame(maxWidth: .infinity)
            .confirmationDialog("¿Eliminar \(gasto.descripcion)?", isPresented: $confirmandoEliminar,
                                titleVisibility: .visible) {
                Button("Eliminar", role: .destructive) {
                    store.eliminarGasto(gasto)
                    dismiss()
                }
                Button("Cancelar", role: .cancel) {}
            } message: {
                Text("Los balances se recalculan solos.")
            }
        }
    }

    /// Ícono, descripción y el total grande.
    private func encabezado(_ gasto: Gasto) -> some View {
        HStack(spacing: 14) {
            IconoGasto(gasto: gasto, tamano: 56)
            VStack(alignment: .leading, spacing: 2) {
                Text(gasto.descripcion)
                    .font(Tipografia.tituloTarjeta)
                    .foregroundStyle(Tema.tinta)
                Text(Formato.dinero(gasto.montoTotal))
                    .font(Tipografia.cifraGrande)
                    .foregroundStyle(Tema.tinta)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
        }
    }

    private func datos(_ gasto: Gasto) -> some View {
        VStack(spacing: 0) {
            fila("Pagó", store.nombreOTu(gasto.pagadoPor))
            Divider()
            fila("Fecha", "\(Formato.diaYMes(gasto.fecha)) · \(Formato.hora(gasto.fecha))")
            Divider()
            fila("Categoría", gasto.categoria.nombre)
        }
        .padding(.horizontal, 16)
        .tarjeta(relleno: 0)
    }

    /// Cuánto le toca a cada participante (a partes iguales; los centavos sobrantes van a los primeros).
    private func partes(_ gasto: Gasto) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            TituloSeccion("Entre \(gasto.divididoEntre.count)")
            VStack(spacing: 0) {
                ForEach(gasto.divididoEntre, id: \.self) { id in
                    if id != gasto.divididoEntre.first {
                        Divider()
                    }
                    HStack(spacing: 12) {
                        if let usuario = store.usuario(id) {
                            AvatarView(usuario: usuario, tamano: 32)
                        }
                        Text(store.nombreOTu(id))
                            .font(Tipografia.cuerpo)
                            .foregroundStyle(Tema.tinta)
                        Spacer(minLength: 8)
                        Text(Formato.dineroExacto(store.parte(de: id, en: gasto)))
                            .font(Tipografia.cuerpoFuerte)
                            .foregroundStyle(Tema.tinta)
                            .monospacedDigit()
                    }
                    .padding(.vertical, 10)
                    .accessibilityElement(children: .combine)
                }
            }
            .padding(.horizontal, 16)
            .tarjeta(relleno: 0)
        }
    }

    private func fila(_ etiqueta: String, _ valor: String) -> some View {
        HStack {
            Text(etiqueta)
                .font(Tipografia.cuerpo)
                .foregroundStyle(Tema.tintaSecundaria)
            Spacer(minLength: 8)
            Text(valor)
                .font(Tipografia.cuerpoFuerte)
                .foregroundStyle(Tema.tinta)
        }
        .padding(.vertical, 12)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    let store = HogarStore.deEjemplo()
    return NavigationStack {
        GastoDetalleView(gastoID: store.gastos.first?.id ?? UUID())
    }
    .environmentObject(store)
}
