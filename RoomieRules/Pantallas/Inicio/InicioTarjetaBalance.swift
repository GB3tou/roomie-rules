import SwiftUI

/// Tarjeta verde con el balance general del usuario actual y sus cifras del mes.
/// Los textos ya vienen armados por `InicioViewModel`.
struct InicioTarjetaBalance: View {
    @EnvironmentObject private var navegacion: Navegacion

    /// "Te deben $50", "Debes $50" o "Estás al corriente".
    let titular: String
    /// Con quién está la deuda. Ej. "Sara te debe $50".
    let detalle: String
    /// Lo que pagó el usuario actual este mes.
    let pagado: Double
    /// Lo que le toca al usuario actual de los gastos de este mes.
    let miParte: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Tu balance general")
                .font(Tipografia.cuerpoFuerte)
                .foregroundStyle(Tema.textoSuaveSobreVerde)
            Text(titular)
                .font(Tipografia.cifraGrande)
                .foregroundStyle(Color.white)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(detalle)
                .font(Tipografia.cuerpo)
                .foregroundStyle(Color.white)
            recuadros
                .padding(.top, 10)
            botonDesglose
                .padding(.top, 6)
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(Tema.verde)
        )
    }

    private var recuadros: some View {
        HStack(spacing: 12) {
            recuadro(etiqueta: "Pagaste este mes", monto: pagado)
            recuadro(etiqueta: "Tu parte", monto: miParte)
        }
    }

    private func recuadro(etiqueta: String, monto: Double) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(etiqueta)
                .font(Tipografia.secundario)
                .foregroundStyle(Tema.textoSuaveSobreVerde)
            Text(Formato.dinero(monto))
                .font(Tipografia.cifra)
                .foregroundStyle(Color.white)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Tema.verdeOscuro)
        )
    }

    private var botonDesglose: some View {
        Button {
            navegacion.verDeudas()
        } label: {
            HStack(spacing: 8) {
                Text("Ver desglose de deudas")
                Image(systemName: "arrow.right")
            }
        }
        .buttonStyle(EstiloBotonPildoraBlanca())
    }
}

#Preview {
    InicioTarjetaBalance(titular: "Te deben $50", detalle: "Sara te debe $50", pagado: 840, miParte: 790)
        .padding(Tema.margen)
        .background(Tema.fondo)
        .environmentObject(Navegacion())
}
