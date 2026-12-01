import Combine
import Foundation

/// El formulario "Nuevo gasto": lo que se va tecleando, la parte de cada quien y la validación.
/// Al guardar le pasa el gasto a `HogarStore`, que es quien decide si es válido.
final class NuevoGastoViewModel: ObservableObject {
    let store: HogarStore

    /// Lo que se teclea en el monto, tal cual.
    @Published var montoTexto = ""
    @Published var descripcion = ""
    @Published var categoria: CategoriaGasto = .servicios
    /// Quién pagó; `nil` = el usuario actual.
    @Published var pagadoPor: UUID?
    /// Roomies que NO participan. Vacío = participan todos, que es lo normal.
    @Published var excluidos: Set<UUID> = []
    @Published var modo: NuevoGastoModo = .iguales
    /// `true` cuando el store rechazó el gasto.
    @Published var mostrandoError = false

    private var suscripcion: AnyCancellable?

    init(store: HogarStore) {
        self.store = store
        suscripcion = store.reenviarCambios(a: objectWillChange)
    }

    // MARK: - Datos del formulario

    /// El monto tecleado como número, o `nil` si no es un número mayor que 0.
    /// Acepta coma o punto como separador decimal.
    var monto: Double? {
        let limpio = montoTexto
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: ",", with: ".")
        guard let valor = Double(limpio), valor.isFinite, valor > 0 else { return nil }
        return valor
    }

    /// Quién pagó: lo que se eligió o, si no se ha tocado nada, el usuario actual.
    var pagadorElegido: UUID {
        pagadoPor ?? store.usuarioActual.id
    }

    /// IDs de quienes participan, en el orden de `store.usuarios` (el mismo que usa el store
    /// para repartir los centavos sobrantes).
    var participantes: [UUID] {
        store.usuarios
            .map { (usuario: Usuario) -> UUID in usuario.id }
            .filter { (id: UUID) -> Bool in !excluidos.contains(id) }
    }

    /// Se puede guardar si hay un monto válido y al menos una persona en la división.
    /// La descripción puede ir vacía: el store usa el nombre de la categoría.
    var esValido: Bool {
        monto != nil && !participantes.isEmpty
    }

    /// Parte de cada participante en pesos, calculada con la misma función que usará el store,
    /// para que lo que se ve coincida al centavo con lo que se guarda.
    var partes: [UUID: Double] {
        let quienes = participantes
        guard let total = monto, !quienes.isEmpty else { return [:] }
        // Por encima del tope el store no acepta el gasto, y un número gigantesco
        // no se puede pasar a centavos: no se muestra ninguna parte.
        guard total <= HogarStore.montoMaximoPorGasto else { return [:] }
        let temporal = Gasto(descripcion: descripcion, montoTotal: total, pagadoPor: pagadorElegido,
                             divididoEntre: quienes, fecha: store.ahora, categoria: categoria)
        let centavos = CalculadoraDeBalances.partesEnCentavos(de: temporal)
        return centavos.mapValues { (valor: Int) -> Double in Dinero.aPesos(valor) }
    }

    // MARK: - Acciones

    /// Agrega o quita a un roomie de la división.
    func alternarParticipante(_ id: UUID) {
        if excluidos.contains(id) {
            excluidos.remove(id)
        } else {
            excluidos.insert(id)
        }
    }

    /// Pide al store que guarde el gasto.
    /// - Returns: `true` si se guardó; si no, muestra el error y regresa `false`.
    func guardar() -> Bool {
        guard let total = monto,
              store.agregarGasto(descripcion: descripcion, montoTotal: total, categoria: categoria,
                                 pagadoPor: pagadorElegido, divididoEntre: participantes) != nil else {
            mostrandoError = true
            return false
        }
        return true
    }
}
