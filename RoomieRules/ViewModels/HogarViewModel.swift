import Combine
import Foundation

/// Lo que muestra Hogar: Modo Compras y la lista del súper, con sus acciones y sus textos.
/// (El calendario solo consulta eventos y guarda qué día se eligió, así que lee el store directo.)
final class HogarViewModel: ObservableObject {
    let store: HogarStore
    /// Mensaje breve que aparece abajo ("Modo Compras activado…").
    @Published var aviso: String?
    /// `true` mientras se pregunta "¿A qué súper vas?".
    @Published var pidiendoLugar = false
    /// Lo que se teclea en esa pregunta.
    @Published var lugar = ""
    /// Lo que se teclea en "Agregar artículo…".
    @Published var nuevoArticulo = ""

    private var suscripcion: AnyCancellable?

    init(store: HogarStore) {
        self.store = store
        suscripcion = store.reenviarCambios(a: objectWillChange)
    }

    // MARK: - Modo Compras

    /// El aviso vigente, o `nil` si nadie está de compras.
    var modoCompras: ModoCompras? {
        store.modoCompras
    }

    var estoyDeCompras: Bool {
        store.estoyDeCompras
    }

    /// Quien está de compras (para su avatar), si sigue en el depa.
    func quienCompra(_ modo: ModoCompras) -> Usuario? {
        store.usuario(modo.activadoPor)
    }

    /// "Sara está en el súper".
    func tituloDeOtro(_ modo: ModoCompras) -> String {
        "\(store.nombre(de: modo.activadoPor)) está en el súper"
    }

    /// "Walmart Universidad · Hace 10 min · Agrega lo que te falte".
    func detalleDeOtro(_ modo: ModoCompras) -> String {
        let tiempo = Formato.tiempoRelativo(modo.inicio, ahora: store.ahora)
        if modo.lugar.isEmpty {
            return "\(tiempo) · Agrega lo que te falte"
        }
        return "\(modo.lugar) · \(tiempo) · Agrega lo que te falte"
    }

    /// "Tus roomies ya saben que estás en Walmart. Palomea lo que vayas echando al carrito."
    func textoActivo(_ modo: ModoCompras) -> String {
        let donde = modo.lugar.isEmpty ? "fuiste al súper" : "estás en \(modo.lugar)"
        return "Tus roomies ya saben que \(donde). Palomea lo que vayas echando al carrito."
    }

    /// "Desde hace 10 min".
    func textoDesde(_ modo: ModoCompras) -> String {
        "Desde \(Formato.tiempoRelativo(modo.inicio, ahora: store.ahora))"
    }

    /// Avisa a los roomies que voy al súper (con el lugar que se tecleó) y lo confirma con un aviso.
    func activarModoCompras() {
        store.activarModoCompras(lugar: lugar)
        lugar = ""
        aviso = "Modo Compras activado. Ya avisamos a tus roomies 🛒"
    }

    func terminarModoCompras() {
        store.terminarModoCompras()
    }

    // MARK: - Lista del súper

    /// Primero lo que falta por comprar y al final lo ya comprado.
    var articulos: [ArtSuper] {
        store.articulosOrdenados
    }

    /// "3 por comprar".
    var textoPorComprar: String {
        "\(store.articulosPorComprar) por comprar"
    }

    var hayComprados: Bool {
        store.articulos.contains { $0.fueComprado }
    }

    /// Agrega lo que se tecleó (el store ignora vacíos y repetidos) y limpia el campo.
    func agregarArticulo() {
        store.agregarArticulo(nuevoArticulo)
        nuevoArticulo = ""
    }

    func limpiarComprados() {
        store.limpiarComprados()
    }
}
