import SwiftUI

/// Detalle de una tarea (se abre desde la lista de Tareas): responsable, vencimiento,
/// a quién le toca las próximas semanas y los botones para palomearla o mandar un Toque.
struct TareaDetalleView: View {
    @EnvironmentObject private var store: HogarStore

    /// Se guarda el ID y no la tarea: así la pantalla siempre muestra la versión actual.
    let tareaID: UUID

    @State private var aviso: String?

    var body: some View {
        Group {
            if let tarea = store.tareas.first(where: { $0.id == tareaID }) {
                contenido(tarea)
            } else {
                EstadoVacio(simbolo: "checklist", titulo: "Esta tarea ya no existe",
                            mensaje: "Puede que se haya restablecido el depa.")
                    .frame(maxHeight: .infinity)
                    .background(Tema.fondo.ignoresSafeArea())
            }
        }
        .navigationTitle("Tarea")
        .navigationBarTitleDisplayMode(.inline)
        .aviso($aviso)
    }

    private func contenido(_ tarea: Tarea) -> some View {
        PantallaDesplazable {
            VStack(alignment: .leading, spacing: 8) {
                Text(tarea.titulo)
                    .font(Tipografia.tituloSeccion)
                    .foregroundStyle(Tema.tinta)
                Pildora(Formato.etiquetaVencimiento(de: tarea, hoy: store.ahora))
            }
            datos(tarea)
            proximasSemanas(tarea)
            acciones(tarea)
        }
    }

    // MARK: - Datos

    private func datos(_ tarea: Tarea) -> some View {
        VStack(spacing: 0) {
            fila("Área", tarea.area.nombre)
            Divider()
            fila("Responsable", store.nombreOTu(tarea.asignadoA))
            Divider()
            fila("Vencimiento", Formato.vencimientoLargo(de: tarea, hoy: store.ahora))
            Divider()
            fila("Estado", tarea.completada ? "Hecha" : (tarea.estaAtrasada(hoy: store.ahora) ? "Atrasada" : "Pendiente"))
            if let toque = tarea.ultimoToque {
                Divider()
                fila("Último Toque", Formato.tiempoRelativo(toque, ahora: store.ahora))
            }
        }
        .padding(.horizontal, 16)
        .tarjeta(relleno: 0)
    }

    private func fila(_ etiqueta: String, _ valor: String) -> some View {
        HStack {
            Text(etiqueta)
                .font(Tipografia.cuerpo)
                .foregroundStyle(Tema.tintaSecundaria)
            Spacer(minLength: 8)
            Text(valor)
                .font(Tipografia.cuerpoFuerte)
                .foregroundStyle(Tema.tinta)
                .multilineTextAlignment(.trailing)
        }
        .padding(.vertical, 12)
        .accessibilityElement(children: .combine)
    }

    // MARK: - Rotación

    /// A quién le toca la tarea las próximas 3 semanas, siguiendo el orden de los roomies.
    @ViewBuilder
    private func proximasSemanas(_ tarea: Tarea) -> some View {
        let usuarios = store.usuarios
        if usuarios.count > 1, tarea.frecuencia == .semanal {
            let actual = usuarios.firstIndex(where: { $0.id == tarea.asignadoA }) ?? 0
            VStack(alignment: .leading, spacing: 12) {
                TituloSeccion("Quién sigue")
                VStack(spacing: 0) {
                    ForEach(1...3, id: \.self) { semanas in
                        if semanas > 1 {
                            Divider()
                        }
                        let lunes = Calendar.roomie.sumar(dias: 7 * semanas, a: store.inicioSemana)
                        let siguiente = usuarios[(actual + semanas) % usuarios.count]
                        fila(Formato.rangoSemana(inicio: lunes), store.nombreOTu(siguiente.id))
                    }
                }
                .padding(.horizontal, 16)
                .tarjeta(relleno: 0)
            }
        }
    }

    // MARK: - Acciones

    @ViewBuilder
    private func acciones(_ tarea: Tarea) -> some View {
        if store.puedeCompletar(tarea) {
            Button(tarea.completada ? "Marcar como pendiente" : "Marcar como hecha") {
                withAnimation {
                    store.alternarCompletada(tarea)
                }
            }
            .buttonStyle(EstiloBotonVerde())
        } else if store.puedeDarToque(tarea) {
            Button("Dar un Toque") {
                if store.darToque(tarea) != nil {
                    aviso = "Toque enviado a \(store.nombre(de: tarea.asignadoA)) 🔔"
                }
            }
            .buttonStyle(EstiloBotonOscuro())
        } else if store.toqueReciente(tarea) {
            Text("Ya le diste un Toque hace poco.")
                .font(Tipografia.secundario)
                .foregroundStyle(Tema.tintaSecundaria)
        }
    }
}

#Preview {
    let store = HogarStore.deEjemplo()
    return NavigationStack {
        TareaDetalleView(tareaID: store.tareas.first?.id ?? UUID())
    }
    .environmentObject(store)
}
