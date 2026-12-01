import Combine
import Foundation

/// Lo que muestra Inicio: saludo, balance del usuario actual, sus tareas pendientes y
/// "Lo que pasa en casa". Los datos salen de `HogarStore`; aquí solo se arman los textos.
final class InicioViewModel: ObservableObject {
    let store: HogarStore
    /// Mensaje breve que aparece abajo ("¡Tarea completada! 🎉").
    @Published var aviso: String?

    private var suscripcion: AnyCancellable?

    init(store: HogarStore) {
        self.store = store
        suscripcion = store.reenviarCambios(a: objectWillChange)
    }

    // MARK: - Encabezado

    /// "Depa Mixcoac · 4 roomies".
    var subtitulo: String {
        "\(store.nombreHogar) · \(store.usuarios.count) roomies"
    }

    /// "Hola, Roberto".
    var saludo: String {
        "Hola, \(store.usuarioActual.nombre)"
    }

    var usuarios: [Usuario] {
        store.usuarios
    }

    // MARK: - Tarjeta de balance

    /// "Te deben $50", "Debes $50" o "Estás al corriente".
    var titularBalance: String {
        let balance = store.miBalance
        // Medio centavo de margen para que un residuo de `Double` no se vea como deuda.
        if balance > 0.005 {
            return "Te deben \(Formato.dinero(balance))"
        }
        if balance < -0.005 {
            return "Debes \(Formato.dinero(abs(balance)))"
        }
        return "Estás al corriente"
    }

    /// "Sara te debe $50", "Sara te debe $50 y Le debes $20 a Ana" o "… y 2 más".
    var detalleBalance: String {
        let lista = store.misTransferencias
        guard let primera = lista.first else {
            return "No le debes a nadie y nadie te debe."
        }
        let inicio = frase(de: primera)
        if lista.count == 1 {
            return inicio
        }
        if lista.count == 2 {
            return "\(inicio) y \(frase(de: lista[1]))"
        }
        return "\(inicio) y \(lista.count - 1) más"
    }

    var pagadoEsteMes: Double {
        store.pagadoPorMiEsteMes
    }

    var miParteEsteMes: Double {
        store.miParteEsteMes
    }

    // MARK: - Listas

    var misTareasPendientes: [Tarea] {
        store.misTareasPendientes
    }

    /// Las 5 líneas más recientes de "Lo que pasa en casa".
    var actividadesRecientes: [Actividad] {
        Array(store.actividadesRecientes.prefix(5))
    }

    // MARK: - Acciones

    /// Palomea una tarea propia y avisa.
    func completar(_ tarea: Tarea) {
        store.alternarCompletada(tarea)
        aviso = "¡Tarea completada! 🎉"
    }

    // MARK: - Ayudantes

    private func frase(de transferencia: Transferencia) -> String {
        let monto = Formato.dinero(transferencia.monto)
        if store.esUsuarioActual(transferencia.para) {
            return "\(store.nombre(de: transferencia.de)) te debe \(monto)"
        }
        return "Le debes \(monto) a \(store.nombre(de: transferencia.para))"
    }
}
