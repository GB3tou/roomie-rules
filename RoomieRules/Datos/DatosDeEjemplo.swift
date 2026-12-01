import Foundation

/// El depa de las pantallas de diseño, leído del JSON local `datos_ejemplo.json`.
/// Son los datos iniciales de la app, de las vistas previas y de las pruebas.
///
/// El JSON no trae fechas fijas sino "hace cuántos días/minutos" o "qué día de la semana":
/// aquí se convierten a fechas relativas al día en que se abre la app (tareas de esta semana,
/// gastos de este mes…), para que la demo siempre se vea viva.
enum DatosDeEjemplo {
    /// Nombre del archivo dentro del bundle de la app.
    static let nombreDelArchivo = "datos_ejemplo"

    /// El depa de ejemplo con fechas relativas a `hoy`. Para la misma fecha devuelve siempre
    /// exactamente lo mismo (todos los IDs vienen fijos en el JSON).
    ///
    /// - Parameters:
    ///   - hoy: el momento en que "se abre la app".
    ///   - calendario: calendario para las cuentas de días y semanas (por defecto, el de la app).
    ///   - bundle: de dónde leer el JSON. Por defecto, el de la app (también desde las pruebas).
    /// - Throws: `ErrorDeDatosDeEjemplo` si el archivo no está en el bundle o no se puede leer.
    static func estado(hoy: Date, calendario: Calendar = Calendar.roomie,
                       bundle: Bundle = Bundle(for: HogarStore.self)) throws -> EstadoHogar {
        guard let url = bundle.url(forResource: nombreDelArchivo, withExtension: "json") else {
            throw ErrorDeDatosDeEjemplo.noEncontrado
        }
        let plantilla: PlantillaHogar
        do {
            let datos = try Data(contentsOf: url)
            plantilla = try JSONDecoder().decode(PlantillaHogar.self, from: datos)
        } catch {
            print("DatosDeEjemplo: no se pudo leer \(nombreDelArchivo).json: \(error)")
            throw ErrorDeDatosDeEjemplo.ilegible
        }
        return plantilla.estado(hoy: hoy, calendario: calendario)
    }
}

/// Lo que puede salir mal al leer `datos_ejemplo.json`. El texto se muestra en la pantalla de error.
enum ErrorDeDatosDeEjemplo: LocalizedError, Equatable {
    /// El archivo no viene dentro de la app.
    case noEncontrado
    /// El archivo existe pero no tiene el formato esperado.
    case ilegible

    var errorDescription: String? {
        switch self {
        case .noEncontrado: return "No se encontraron los datos iniciales del depa."
        case .ilegible: return "Los datos iniciales del depa están dañados."
        }
    }
}

// MARK: - Forma del JSON

/// El contenido de `datos_ejemplo.json`. Los roomies se leen tal cual como `Usuario`;
/// lo demás trae fechas relativas que `estado(hoy:calendario:)` convierte en fechas reales.
private struct PlantillaHogar: Decodable {
    let nombreHogar: String
    let usuarioActualID: UUID
    /// En el orden en que rotan las tareas.
    let usuarios: [Usuario]
    let tareas: [PlantillaTarea]
    /// Del más nuevo al más viejo.
    let gastos: [PlantillaGasto]
    /// En el orden en que se fueron agregando.
    let articulos: [PlantillaArticulo]
    let modoCompras: PlantillaModoCompras?
    /// De la más nueva a la más vieja.
    let actividades: [PlantillaActividad]
    let eventos: [PlantillaEvento]

    func estado(hoy: Date, calendario: Calendar) -> EstadoHogar {
        let inicioDeHoy = calendario.startOfDay(for: hoy)
        let lunes = calendario.inicioDeSemana(para: hoy)
        let inicioDelMes = calendario.dateInterval(of: .month, for: hoy)?.start ?? inicioDeHoy

        func hace(minutos: Int) -> Date {
            hoy.addingTimeInterval(TimeInterval(-minutos * 60))
        }

        // Una tarea diaria vence hoy. Una semanal vence en su día de esta semana, pero si ese día ya
        // pasó (la demo se abre en fin de semana) vence hoy, para no arrancar con tareas atrasadas.
        var tareasDelDepa: [Tarea] = []
        for tarea in tareas {
            let diaLimite = max(calendario.sumar(dias: tarea.diaLimite, a: lunes), inicioDeHoy)
            tareasDelDepa.append(Tarea(id: tarea.id, titulo: tarea.titulo, area: tarea.area,
                                       asignadoA: tarea.asignadoA, completada: tarea.completada,
                                       fechaLim: tarea.frecuencia == .diaria ? inicioDeHoy : diaLimite,
                                       frecuencia: tarea.frecuencia))
        }

        // Si "hace N días" cae en el mes pasado (la demo se abre a principios de mes), el gasto se
        // registra el día 1 de este mes, separado un minuto del siguiente para conservar el orden.
        // Así el total del mes siempre es el mismo.
        var gastosDelDepa: [Gasto] = []
        for (indice, gasto) in gastos.enumerated() {
            let deseada = calendario.sumar(dias: -gasto.haceDias, a: hoy)
            let minima = inicioDelMes.addingTimeInterval(TimeInterval((gastos.count - 1 - indice) * 60))
            gastosDelDepa.append(Gasto(id: gasto.id, descripcion: gasto.descripcion, montoTotal: gasto.montoTotal,
                                       pagadoPor: gasto.pagadoPor, divididoEntre: gasto.divididoEntre,
                                       fecha: max(deseada, minima), categoria: gasto.categoria))
        }

        var articulosDelDepa: [ArtSuper] = []
        for articulo in articulos {
            articulosDelDepa.append(ArtSuper(id: articulo.id, nombre: articulo.nombre, fueComprado: articulo.fueComprado,
                                             agregadoPor: articulo.agregadoPor,
                                             fechaAgregado: hace(minutos: articulo.haceMinutos)))
        }

        var actividadesDelDepa: [Actividad] = []
        for actividad in actividades {
            actividadesDelDepa.append(Actividad(id: actividad.id, tipo: actividad.tipo, usuarioID: actividad.usuarioID,
                                                texto: actividad.texto, detalle: actividad.detalle,
                                                gastoID: actividad.gastoID, fecha: hace(minutos: actividad.haceMinutos)))
        }

        // `dia` cuenta desde el lunes de esta semana: 3 = jueves, 5 = sábado, 8 = martes siguiente.
        var eventosDelDepa: [Evento] = []
        for evento in eventos {
            let inicioDelDia = calendario.sumar(dias: evento.dia, a: lunes)
            let fecha = calendario.date(bySettingHour: evento.hora, minute: 0, second: 0, of: inicioDelDia) ?? inicioDelDia
            eventosDelDepa.append(Evento(id: evento.id, titulo: evento.titulo, fecha: fecha,
                                         tipo: evento.tipo, creadoPor: evento.creadoPor))
        }

        var modo: ModoCompras?
        if let plantilla = modoCompras {
            modo = ModoCompras(activadoPor: plantilla.activadoPor, lugar: plantilla.lugar,
                               inicio: hace(minutos: plantilla.haceMinutos))
        }

        return EstadoHogar(
            nombreHogar: nombreHogar,
            usuarios: usuarios,
            usuarioActualID: usuarioActualID,
            tareas: tareasDelDepa,
            gastos: gastosDelDepa,
            articulos: articulosDelDepa,
            eventos: eventosDelDepa,
            actividades: actividadesDelDepa,
            modoCompras: modo,
            inicioSemanaRotacion: lunes,
            ultimaRevisionDiaria: inicioDeHoy
        )
    }
}

private struct PlantillaTarea: Decodable {
    let id: UUID
    let titulo: String
    let area: AreaHogar
    let asignadoA: UUID
    let completada: Bool
    let frecuencia: FrecuenciaTarea
    /// Día límite contado desde el lunes de esta semana: 0 = lunes … 6 = domingo.
    let diaLimite: Int
}

private struct PlantillaGasto: Decodable {
    let id: UUID
    let descripcion: String
    let montoTotal: Double
    let pagadoPor: UUID
    let divididoEntre: [UUID]
    let categoria: CategoriaGasto
    let haceDias: Int
}

private struct PlantillaArticulo: Decodable {
    let id: UUID
    let nombre: String
    let fueComprado: Bool
    let agregadoPor: UUID
    let haceMinutos: Int
}

private struct PlantillaModoCompras: Decodable {
    let activadoPor: UUID
    let lugar: String
    let haceMinutos: Int
}

private struct PlantillaActividad: Decodable {
    let id: UUID
    let tipo: TipoActividad
    let usuarioID: UUID
    /// Igual al que arma `HogarStore`, para que se comporte como uno real
    /// (por ejemplo, al quitar la palomita de "Lavar trastes" se retira su línea).
    let texto: String
    let detalle: String?
    let gastoID: UUID?
    let haceMinutos: Int
}

private struct PlantillaEvento: Decodable {
    let id: UUID
    let titulo: String
    let tipo: TipoEvento
    let creadoPor: UUID
    /// Días desde el lunes de esta semana.
    let dia: Int
    /// Hora del día (0–23).
    let hora: Int
}
