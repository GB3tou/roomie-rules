import SwiftUI

/// La app ya cargada: una barra con las cuatro pestañas (Inicio, Tareas, Gastos y Hogar).
/// Cada pestaña tiene su propio `NavigationStack`, así que sus `NavigationLink` empujan
/// pantallas de detalle sin salir de la pestaña.
///
/// La pestaña elegida vive en `Navegacion`, para que cualquier pantalla pueda mandar a otra.
struct VistaPrincipal: View {
    @EnvironmentObject private var store: HogarStore
    @EnvironmentObject private var navegacion: Navegacion
    /// Si la app está en primer plano, inactiva o en segundo plano.
    @Environment(\.scenePhase) private var fase

    var body: some View {
        TabView(selection: $navegacion.tab) {
            NavigationStack {
                InicioView(store: store)
            }
            .pestana("Inicio", simbolo: "house", tab: .inicio)
            NavigationStack {
                TareasView(store: store)
            }
            .pestana("Tareas", simbolo: "checkmark.square", tab: .tareas)
            NavigationStack {
                GastosView(store: store)
            }
            .pestana("Gastos", simbolo: "creditcard", tab: .gastos)
            NavigationStack {
                HogarView(store: store)
            }
            .pestana("Hogar", simbolo: "sofa", tab: .hogar)
        }
        .onChange(of: fase) { _, nueva in
            // Al volver a la app puede ser otro día u otra semana: las tareas se ponen al corriente.
            if nueva == .active {
                store.actualizarRotacionSiHaceFalta()
            }
        }
    }
}

private extension View {
    /// Convierte una pantalla en pestaña: le pone ícono, título y la etiqueta con la que
    /// `TabView(selection:)` sabe cuál es. Se usa `.tabItem` + `.tag` (y no `Tab(...)`,
    /// que es de iOS 18) para que compile con iOS 17.
    func pestana(_ titulo: String, simbolo: String, tab: TabPrincipal) -> some View {
        self
            // El fondo de las pantallas es crema; la barra de pestañas va en blanco y siempre
            // visible, como en el diseño (por defecto se vuelve transparente al llegar al final).
            .toolbarBackground(.visible, for: .tabBar)
            .toolbarBackground(Color.white, for: .tabBar)
            .tabItem {
                Label(titulo, systemImage: simbolo)
            }
            .tag(tab)
    }
}

extension View {
    /// Para la pantalla principal de cada pestaña: esconde la barra de navegación, porque la
    /// pantalla ya dibuja su propio encabezado. Las pantallas de detalle sí la muestran (con "Atrás").
    func sinBarraDeNavegacion() -> some View {
        toolbar(.hidden, for: .navigationBar)
    }
}

#Preview {
    let store = HogarStore.deEjemplo()
    return VistaPrincipal()
        .environmentObject(store)
        .environmentObject(Navegacion())
}
