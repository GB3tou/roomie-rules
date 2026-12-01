import SwiftUI

/// Punto de entrada de la app. La carga de los datos y la pantalla de error viven en `VistaRaiz`.
@main
struct RoomieRulesApp: App {
    /// Prepara las notificaciones antes de mostrar la primera pantalla.
    init() {
        // Para que los avisos (Toque, Modo Compras) se vean como banner aunque la app esté abierta.
        NotificadorLocal.compartido.configurar()
    }

    var body: some Scene {
        WindowGroup {
            VistaRaiz()
                // Español de México y semana que empieza en lunes, sin importar cómo esté el teléfono.
                .environment(\.locale, Locale.roomie)
                .environment(\.calendar, Calendar.roomie)
                // El diseño solo contempla modo claro.
                .preferredColorScheme(.light)
                .tint(Tema.verde)
        }
    }
}
