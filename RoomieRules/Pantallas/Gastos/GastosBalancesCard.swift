import SwiftUI

/// Tarjeta "Balance de cada quien": una fila por roomie con cuánto le deben o cuánto debe.
struct GastosBalancesCard: View {
    @EnvironmentObject private var store: HogarStore

    /// Ya calculados por `GastosViewModel`, en el orden del depa.
    let balances: [BalanceDeRoomie]

    var body: some View {
        VStack(spacing: 0) {
            ForEach(balances) { item in
                if item.id != balances.first?.id {
                    Divider()
                }
                fila(item.usuario, balance: item.balance)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 4)
        .tarjeta(relleno: 0)
    }

    /// Avatar, nombre y, a la derecha, el balance con su etiqueta.
    private func fila(_ usuario: Usuario, balance: Double) -> some View {
        HStack(alignment: .center, spacing: 12) {
            AvatarView(usuario: usuario, tamano: 36)
            Text(store.nombreOTu(usuario.id))
                .font(Tipografia.cuerpoFuerte)
                .foregroundStyle(Tema.tinta)
                .lineLimit(1)
            Spacer(minLength: 8)
            VStack(alignment: .trailing, spacing: 2) {
                Text(GastosBalancesCard.monto(balance))
                    .font(Tipografia.cuerpoFuerte)
                    .foregroundStyle(GastosBalancesCard.color(balance))
                Text(GastosBalancesCard.etiqueta(balance))
                    .font(Tipografia.secundario)
                    .foregroundStyle(Tema.tintaSecundaria)
            }
            .fixedSize()
        }
        .padding(.vertical, 12)
        .accessibilityElement(children: .combine)
    }

    // Se usa medio centavo como margen para que un residuo de `Double` no se vea como deuda.

    /// "+$50", "-$50" o "$0".
    private static func monto(_ balance: Double) -> String {
        if balance > 0.005 {
            return "+" + Formato.dinero(balance)
        }
        if balance < -0.005 {
            return "-" + Formato.dinero(abs(balance))
        }
        return "$0"
    }

    /// Verde si le deben, rojo si debe, gris si está a mano.
    private static func color(_ balance: Double) -> Color {
        if balance > 0.005 {
            return Tema.verde
        }
        if balance < -0.005 {
            return Tema.alerta
        }
        return Tema.tintaSecundaria
    }

    /// "le deben", "debe" o "a mano".
    private static func etiqueta(_ balance: Double) -> String {
        if balance > 0.005 {
            return "le deben"
        }
        if balance < -0.005 {
            return "debe"
        }
        return "a mano"
    }
}

#Preview {
    let store = HogarStore.deEjemplo()
    return PantallaDesplazable {
        GastosBalancesCard(balances: GastosViewModel(store: store).balances)
    }
    .environmentObject(store)
}
