import SwiftUI

/// Sección "Quién le debe a quién": las deudas ya simplificadas, el balance de cada roomie
/// y una nota que explica cómo se calcula.
struct GastosDeudasView: View {
    let transferencias: [Transferencia]
    /// Ej. "Con 3 pagos quedan todos a mano."
    let resumen: String
    let balances: [BalanceDeRoomie]
    /// Se llama cuando se confirma que una deuda ya se pagó.
    let alSaldar: (Transferencia) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            bloqueDeudas
            VStack(alignment: .leading, spacing: 12) {
                TituloSeccion("Balance de cada quien")
                GastosBalancesCard(balances: balances)
            }
            Text("RoomieRules calcula el balance neto de cada quien y lo convierte en la menor cantidad de pagos posible, sin cobros en círculo.")
                .font(Tipografia.secundario)
                .foregroundStyle(Tema.tintaSecundaria)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Las tarjetas de deuda o, si nadie le debe a nadie, el estado vacío.
    @ViewBuilder
    private var bloqueDeudas: some View {
        if transferencias.isEmpty {
            EstadoVacio(simbolo: "checkmark.seal",
                        titulo: "Todos a mano",
                        mensaje: "Nadie le debe a nadie. ¡Así da gusto!")
                .tarjeta()
        } else {
            VStack(alignment: .leading, spacing: 12) {
                Text(resumen)
                    .font(Tipografia.cuerpo)
                    .foregroundStyle(Tema.tintaSecundaria)
                ForEach(transferencias) { transferencia in
                    GastosDeudaFila(transferencia: transferencia) {
                        alSaldar(transferencia)
                    }
                }
            }
        }
    }
}

#Preview {
    let store = HogarStore.deEjemplo()
    let viewModel = GastosViewModel(store: store)
    return PantallaDesplazable {
        GastosDeudasView(transferencias: viewModel.transferencias, resumen: viewModel.resumenDeudas,
                         balances: viewModel.balances, alSaldar: { _ in })
    }
    .environmentObject(store)
}
