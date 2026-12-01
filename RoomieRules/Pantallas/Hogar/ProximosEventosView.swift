import SwiftUI

/// Todas las visitas y eventos de hoy en adelante, del más cercano al más lejano
/// (se abre desde el calendario de Hogar). Mantener presionado un evento ofrece eliminarlo.
struct ProximosEventosView: View {
    @EnvironmentObject private var store: HogarStore

    var body: some View {
        PantallaDesplazable {
            let eventos = store.proximosEventos
            if eventos.isEmpty {
                EstadoVacio(simbolo: "calendar", titulo: "Nada apuntado",
                            mensaje: "Agrega una visita o evento desde el calendario.")
                    .tarjeta()
            } else {
                ForEach(eventos) { evento in
                    VStack(alignment: .leading, spacing: 10) {
                        Text(Formato.diaSemana(evento.fecha) + " " + Formato.diaYMes(evento.fecha))
                            .font(Tipografia.etiqueta)
                            .foregroundStyle(Tema.tintaSecundaria)
                        HogarEventoFila(evento: evento)
                    }
                    .tarjeta()
                }
            }
        }
        .navigationTitle("Próximos eventos")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        ProximosEventosView()
    }
    .environmentObject(HogarStore.deEjemplo())
}
