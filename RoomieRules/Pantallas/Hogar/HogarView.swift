import SwiftUI

/// Pantalla Hogar: Modo Compras, lista del súper colaborativa y calendario del depa.
struct HogarView: View {
    @StateObject private var viewModel: HogarViewModel

    init(store: HogarStore) {
        _viewModel = StateObject(wrappedValue: HogarViewModel(store: store))
    }

    var body: some View {
        PantallaDesplazable {
            EncabezadoPantalla(subtitulo: "Convivencia", titulo: "Hogar")
            HogarModoComprasCard(viewModel: viewModel)
            HogarListaSuperView(viewModel: viewModel)
            HogarCalendarioCard()
        }
        .sinBarraDeNavegacion()
        .aviso($viewModel.aviso)
    }
}

#Preview {
    let store = HogarStore.deEjemplo()
    return NavigationStack {
        HogarView(store: store)
    }
    .environmentObject(store)
    .environmentObject(Navegacion())
}
