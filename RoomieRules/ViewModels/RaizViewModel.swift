import Combine
import Foundation

/// Arranque de la app: carga el depa (lo guardado en `UserDefaults` o, la primera vez,
/// el JSON local de ejemplo) y dice qué pantalla mostrar mientras tanto.
final class RaizViewModel: ObservableObject {
    /// En qué punto del arranque va la app.
    enum Fase {
        /// Todavía no termina de leer los datos.
        case cargando
        /// Los datos están listos: ya se puede mostrar la app.
        case lista(HogarStore)
        /// No se pudieron leer los datos; el texto explica por qué.
        case error(String)
    }

    @Published private(set) var fase: Fase = .cargando

    /// Cómo se crea el store. En la app, con `UserDefaults` y el JSON del bundle;
    /// en pruebas se puede cambiar para simular un error.
    private let crearStore: () throws -> HogarStore

    init(crearStore: @escaping () throws -> HogarStore = { try HogarStore() }) {
        self.crearStore = crearStore
    }

    /// Lee los datos. Se llama al abrir la app y desde el botón "Reintentar".
    func cargar() {
        fase = .cargando
        do {
            fase = .lista(try crearStore())
        } catch {
            fase = .error(error.localizedDescription)
        }
    }
}
