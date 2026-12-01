import SwiftUI

/// Pantalla Inicio (dashboard): balance, tareas de la semana y lo que pasa en casa.
struct InicioView: View {
    @StateObject private var viewModel: InicioViewModel
    @EnvironmentObject private var navegacion: Navegacion

    init(store: HogarStore) {
        _viewModel = StateObject(wrappedValue: InicioViewModel(store: store))
    }

    var body: some View {
        PantallaDesplazable {
            encabezado
            InicioTarjetaBalance(titular: viewModel.titularBalance,
                                 detalle: viewModel.detalleBalance,
                                 pagado: viewModel.pagadoEsteMes,
                                 miParte: viewModel.miParteEsteMes)
            seccionTareas
            seccionActividad
        }
        .sinBarraDeNavegacion()
        .aviso($viewModel.aviso)
    }

    /// Saludo y, a la derecha, los avatares: llevan a la pantalla "Roomies".
    private var encabezado: some View {
        EncabezadoPantalla(subtitulo: viewModel.subtitulo, titulo: viewModel.saludo) {
            NavigationLink {
                RoomiesView()
            } label: {
                GrupoAvataresView(usuarios: viewModel.usuarios)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Roomies del depa")
        }
    }

    private var seccionTareas: some View {
        VStack(alignment: .leading, spacing: 12) {
            TituloSeccion("Tus tareas esta semana") {
                Button("Ver todas") {
                    navegacion.verTareas()
                }
                .font(Tipografia.cuerpoFuerte)
                .foregroundStyle(Tema.verde)
            }
            listaDeTareas
        }
    }

    @ViewBuilder
    private var listaDeTareas: some View {
        let pendientes = viewModel.misTareasPendientes
        if pendientes.isEmpty {
            EstadoVacio(simbolo: "checkmark.circle", titulo: "¡Todo listo!",
                        mensaje: "No tienes tareas pendientes esta semana.")
                .tarjeta()
        } else {
            ForEach(pendientes) { tarea in
                InicioTareaFila(tarea: tarea) {
                    withAnimation {
                        viewModel.completar(tarea)
                    }
                }
            }
        }
    }

    private var seccionActividad: some View {
        VStack(alignment: .leading, spacing: 12) {
            TituloSeccion("Lo que pasa en casa")
            listaDeActividad
        }
    }

    @ViewBuilder
    private var listaDeActividad: some View {
        let recientes = viewModel.actividadesRecientes
        if recientes.isEmpty {
            EstadoVacio(simbolo: "bubble.left.and.bubble.right", titulo: "Todo tranquilo",
                        mensaje: "Aquí verás lo que vaya pasando en el depa.")
                .tarjeta()
        } else {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(recientes.enumerated()), id: \.element.id) { indice, item in
                    if indice > 0 {
                        Divider()
                    }
                    InicioActividadFila(actividad: item)
                }
            }
            .tarjeta()
        }
    }
}

#Preview {
    let store = HogarStore.deEjemplo()
    return NavigationStack {
        InicioView(store: store)
    }
    .environmentObject(store)
    .environmentObject(Navegacion())
}
