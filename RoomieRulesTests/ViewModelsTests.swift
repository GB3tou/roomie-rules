import Combine
import XCTest
@testable import RoomieRules

/// Pruebas de la lógica que vive en los ViewModels (la de los datos ya la cubre `HogarStoreTests`).
final class ViewModelsTests: XCTestCase {
    /// Miércoles 11 de noviembre de 2026, 12:00, con los datos de ejemplo.
    private func crearStore() throws -> HogarStore {
        let hoy = try XCTUnwrap(Calendar.roomie.date(from: DateComponents(year: 2026, month: 11, day: 11, hour: 12)))
        return try HogarStore(almacen: AlmacenEnMemoria(), notificador: NotificadorDePrueba(), reloj: { hoy })
    }

    func testNuevoGastoRepartePartesIgualesYGuarda() throws {
        let store = try crearStore()
        let viewModel = NuevoGastoViewModel(store: store)
        viewModel.montoTexto = "840"
        viewModel.descripcion = "Recibo de luz"

        XCTAssertTrue(viewModel.esValido)
        XCTAssertEqual(viewModel.partes.count, 4)
        XCTAssertEqual(viewModel.partes[store.usuarioActual.id] ?? 0, 210, accuracy: 0.001)

        XCTAssertTrue(viewModel.guardar())
        XCTAssertEqual(store.gastos.count, 5)
        XCTAssertFalse(viewModel.mostrandoError)
    }

    func testNuevoGastoConMontoInvalidoNoGuardaYMuestraElError() throws {
        let store = try crearStore()
        let viewModel = NuevoGastoViewModel(store: store)
        viewModel.montoTexto = "abc"

        XCTAssertFalse(viewModel.esValido)
        XCTAssertFalse(viewModel.guardar())
        XCTAssertTrue(viewModel.mostrandoError)
        XCTAssertEqual(store.gastos.count, 4)
    }

    func testNuevoGastoSinNadieEnLaDivisionNoEsValido() throws {
        let store = try crearStore()
        let viewModel = NuevoGastoViewModel(store: store)
        viewModel.montoTexto = "100,50"
        XCTAssertEqual(viewModel.monto ?? 0, 100.5, accuracy: 0.001)

        for usuario in store.usuarios {
            viewModel.alternarParticipante(usuario.id)
        }

        XCTAssertFalse(viewModel.esValido)
        XCTAssertTrue(viewModel.partes.isEmpty)
    }

    func testElViewModelSeEnteraCuandoCambiaElStore() throws {
        let store = try crearStore()
        let viewModel = InicioViewModel(store: store)
        var avisos = 0
        let suscripcion = viewModel.objectWillChange.sink { _ in avisos += 1 }

        store.agregarArticulo("Pan")

        XCTAssertGreaterThan(avisos, 0)
        suscripcion.cancel()
    }

    func testInicioArmaElTitularDelBalance() throws {
        let viewModel = InicioViewModel(store: try crearStore())
        XCTAssertEqual(viewModel.titularBalance, "Te deben $50")
        XCTAssertEqual(viewModel.detalleBalance, "Sara te debe $50")
    }
}
