import Foundation

/// Guarda el estado del depa en `UserDefaults`, como JSON bajo una sola clave.
///
/// Nunca truena: si algo falla al leer o escribir, lo anota en la consola y sigue. Lo peor que
/// puede pasar es que la app vuelva a arrancar con los datos de ejemplo; en ese caso lo que no
/// se pudo leer queda guardado en `claveRespaldo`.
// shortcut: UserDefaults conviene para datos chicos (unos cientos de gastos); si el depa guarda años de historial, pasar a un archivo o a SwiftData.
struct AlmacenEnUserDefaults: AlmacenDeEstado {
    let defaults: UserDefaults
    /// Clave bajo la que se guarda el JSON del estado.
    let clave: String

    /// - Parameters:
    ///   - defaults: dónde guardar. Por defecto, los de la app; en pruebas, un `UserDefaults(suiteName:)` propio.
    ///   - clave: nombre de la clave. Por defecto, `"estadoHogar"`.
    init(defaults: UserDefaults = .standard, clave: String = "estadoHogar") {
        self.defaults = defaults
        self.clave = clave
    }

    /// Clave donde queda el último estado que no se pudo leer.
    var claveRespaldo: String {
        clave + ".respaldo"
    }

    /// Lee el estado guardado. Devuelve `nil` si no hay nada o si ya no corresponde al modelo actual.
    ///
    /// Si hay datos pero no se pueden leer, se copian a `claveRespaldo` antes de regresar `nil`:
    /// la app va a guardar los datos de ejemplo encima y así no se pierden los del usuario.
    func cargar() -> EstadoHogar? {
        guard let datos = defaults.data(forKey: clave) else { return nil }
        do {
            return try JSONDecoder().decode(EstadoHogar.self, from: datos)
        } catch {
            print("AlmacenEnUserDefaults: no se pudo leer el estado guardado: \(error)")
            // shortcut: solo se conserva el respaldo más reciente; con migraciones de verdad (versión 2) ya no haría falta.
            defaults.set(datos, forKey: claveRespaldo)
            defaults.removeObject(forKey: clave)
            return nil
        }
    }

    /// Guarda el estado completo, reemplazando lo que hubiera.
    func guardar(_ estado: EstadoHogar) {
        do {
            defaults.set(try JSONEncoder().encode(estado), forKey: clave)
        } catch {
            print("AlmacenEnUserDefaults: no se pudo guardar el estado: \(error)")
        }
    }
}
