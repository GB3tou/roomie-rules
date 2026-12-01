import Combine
import Foundation

/// Lo que muestra Tareas: la semana, el avance y la lista ordenada; y la acción de mandar un Toque.
final class TareasViewModel: ObservableObject {
    let store: HogarStore
    /// Mensaje breve que aparece abajo ("Toque enviado a Sara 🔔").
    @Published var aviso: String?

    private var suscripcion: AnyCancellable?

    init(store: HogarStore) {
        self.store = store
        suscripcion = store.reenviarCambios(a: objectWillChange)
    }

    /// "Semana del 9 al 15 de noviembre".
    var subtitulo: String {
        Formato.rangoSemana(inicio: store.inicioSemana)
    }

    /// Mías pendientes, luego las de los demás y al final las completadas.
    var tareas: [Tarea] {
        store.tareasOrdenadas
    }

    /// "1 de 5 listas".
    var textoAvance: String {
        "\(store.tareasCompletadas) de \(store.tareas.count) listas"
    }

    /// Proporción de tareas hechas, de 0 a 1 (0 si no hay tareas).
    var proporcion: Double {
        let total = store.tareas.count
        return total == 0 ? 0 : Double(store.tareasCompletadas) / Double(total)
    }

    /// Manda el Toque y, si se envió, muestra el aviso.
    func darToque(_ tarea: Tarea) {
        if store.darToque(tarea) != nil {
            aviso = "Toque enviado a \(store.nombre(de: tarea.asignadoA)) 🔔"
        }
    }
}
