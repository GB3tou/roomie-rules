import SwiftUI

/// Pantalla Tareas: avance de la semana, responsables por área, palomear y mandar un Toque.
/// Tocar el título de una tarea abre su detalle.
struct TareasView: View {
    @StateObject private var viewModel: TareasViewModel

    init(store: HogarStore) {
        _viewModel = StateObject(wrappedValue: TareasViewModel(store: store))
    }

    var body: some View {
        PantallaDesplazable {
            EncabezadoPantalla(subtitulo: viewModel.subtitulo, titulo: "Tareas")
            TareasProgresoCard(textoAvance: viewModel.textoAvance, proporcion: viewModel.proporcion)
            seccionLista
            notaAlPie
        }
        .sinBarraDeNavegacion()
        .aviso($viewModel.aviso)
    }

    // MARK: - Partes

    private var seccionLista: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("RESPONSABLES POR ÁREA")
                .font(Tipografia.etiqueta)
                .tracking(0.8)
                .foregroundStyle(Tema.tintaSecundaria)
                .padding(.bottom, 2)
            lista
        }
    }

    @ViewBuilder
    private var lista: some View {
        let tareas = viewModel.tareas
        if tareas.isEmpty {
            EstadoVacio(simbolo: "checklist", titulo: "Sin tareas",
                        mensaje: "Todavía no hay tareas asignadas esta semana.")
                .tarjeta()
        } else {
            ForEach(tareas) { tarea in
                TareasFila(tarea: tarea, alDarToque: viewModel.darToque)
            }
        }
    }

    private var notaAlPie: some View {
        Text("El Toque manda un recordatorio amistoso ya escrito, para que nadie tenga que cobrar la limpieza en persona.")
            .font(Tipografia.secundario)
            .foregroundStyle(Tema.tintaSecundaria)
            .fixedSize(horizontal: false, vertical: true)
    }
}

#Preview {
    let store = HogarStore.deEjemplo()
    return NavigationStack {
        TareasView(store: store)
    }
    .environmentObject(store)
    .environmentObject(Navegacion())
}
