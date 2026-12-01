import Combine
import Foundation

/// El balance de un roomie, listo para mostrarse en "Balance de cada quien".
struct BalanceDeRoomie: Identifiable {
    let usuario: Usuario
    /// Positivo = le deben, negativo = debe.
    let balance: Double

    var id: UUID {
        usuario.id
    }
}

/// Lo que muestra Gastos: historial, deudas simplificadas y balances; y las acciones de
/// abrir "Nuevo gasto" y marcar una deuda como pagada.
final class GastosViewModel: ObservableObject {
    let store: HogarStore
    /// `true` mientras se muestra la hoja "Nuevo gasto".
    @Published var mostrandoFormulario = false
    /// Mensaje breve que aparece abajo ("Gasto registrado ✅").
    @Published var aviso: String?

    private var suscripcion: AnyCancellable?

    init(store: HogarStore) {
        self.store = store
        suscripcion = store.reenviarCambios(a: objectWillChange)
    }

    /// "Noviembre · $3,160 en total".
    var subtitulo: String {
        "\(Formato.mes(store.ahora)) · \(Formato.dinero(store.totalDelMes)) en total"
    }

    /// Del más reciente al más viejo, incluidos los pagos entre roomies.
    var gastos: [Gasto] {
        store.gastosOrdenados
    }

    /// "Quién le debe a quién", ya simplificado.
    var transferencias: [Transferencia] {
        store.transferencias
    }

    /// "Con 1 pago quedan todos a mano." / "Con 3 pagos quedan todos a mano."
    var resumenDeudas: String {
        let cantidad = transferencias.count
        return "Con \(cantidad) \(cantidad == 1 ? "pago" : "pagos") quedan todos a mano."
    }

    /// El balance de cada roomie, en el orden del depa. Se calcula una sola vez para todos.
    var balances: [BalanceDeRoomie] {
        let centavos = CalculadoraDeBalances.balancesEnCentavos(gastos: store.gastos, usuarios: store.usuarios)
        return store.usuarios.map { (usuario: Usuario) -> BalanceDeRoomie in
            BalanceDeRoomie(usuario: usuario, balance: Dinero.aPesos(centavos[usuario.id] ?? 0))
        }
    }

    /// Registra que la deuda ya se pagó y avisa.
    func liquidar(_ transferencia: Transferencia) {
        store.liquidar(transferencia)
        aviso = "Deuda saldada ✅"
    }

    /// Lo llama "Nuevo gasto" al guardar.
    func gastoRegistrado() {
        aviso = "Gasto registrado ✅"
    }
}
