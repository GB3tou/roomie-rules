import SwiftUI

/// Hoja "Nuevo gasto": monto, descripción, categoría, quién pagó y entre quiénes se divide.
/// Lo que se teclea y la validación viven en `NuevoGastoViewModel`.
struct NuevoGastoView: View {
    @StateObject private var viewModel: NuevoGastoViewModel
    @Environment(\.dismiss) private var dismiss
    @FocusState private var montoEnfocado: Bool

    /// Se llama después de guardar el gasto (la pantalla muestra el aviso).
    private let alGuardar: () -> Void

    /// - Parameters:
    ///   - store: dónde se guarda el gasto.
    ///   - alGuardar: se llama una vez que el gasto quedó guardado.
    init(store: HogarStore, alGuardar: @escaping () -> Void) {
        _viewModel = StateObject(wrappedValue: NuevoGastoViewModel(store: store))
        self.alGuardar = alGuardar
    }

    var body: some View {
        NavigationStack {
            formulario
                .navigationTitle("Nuevo gasto")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    barraDeHerramientas
                }
                .alert("No se pudo guardar", isPresented: $viewModel.mostrandoError) {
                    Button("Entendido", role: .cancel) {}
                } message: {
                    Text("Revisa el monto y que haya al menos una persona en la división.")
                }
        }
        .presentationDragIndicator(.visible)
        .onAppear(perform: enfocarMonto)
    }

    // MARK: - Secciones

    /// Contenido desplazable del formulario, sobre fondo blanco.
    private var formulario: some View {
        ScrollView(.vertical) {
            VStack(alignment: .leading, spacing: 24) {
                seccionMonto
                seccionDescripcion
                seccionPagador
                seccionDivision
            }
            .padding(.horizontal, Tema.margen)
            .padding(.top, 16)
            .padding(.bottom, 32)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Tema.tarjeta.ignoresSafeArea())
    }

    /// "Monto total" y el número grande.
    private var seccionMonto: some View {
        VStack(spacing: 4) {
            Text("Monto total")
                .font(Tipografia.etiqueta)
                .foregroundStyle(Tema.tintaSecundaria)
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text("$")
                    .font(.system(size: 40, weight: .bold))
                    .foregroundStyle(Tema.tintaSecundaria)
                campoMonto
            }
        }
        .frame(maxWidth: .infinity)
    }

    /// Campo del monto: crece con lo que se teclea en lugar de ocupar todo el ancho.
    private var campoMonto: some View {
        TextField("0", text: $viewModel.montoTexto)
            .font(.system(size: 56, weight: .bold))
            .foregroundStyle(Tema.tinta)
            .keyboardType(.decimalPad)
            .focused($montoEnfocado)
            .fixedSize()
            .accessibilityLabel("Monto total")
    }

    /// "Descripción", su campo y, justo debajo, las categorías.
    private var seccionDescripcion: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 8) {
                etiqueta("Descripción")
                campoDescripcion
            }
            chipsDeCategoria
        }
    }

    /// Campo de texto con fondo crema y borde fino.
    private var campoDescripcion: some View {
        let forma = RoundedRectangle(cornerRadius: Tema.radioControl, style: .continuous)
        return TextField("Ej. Recibo de luz", text: $viewModel.descripcion)
            .font(Tipografia.cuerpo)
            .foregroundStyle(Tema.tinta)
            .submitLabel(.done)
            .padding(16)
            .background(forma.fill(Tema.campo))
            .overlay(forma.strokeBorder(Tema.borde, lineWidth: 1))
    }

    /// Un chip por categoría elegible. Se desplaza de lado por si no cabe en pantallas angostas.
    private var chipsDeCategoria: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(CategoriaGasto.seleccionables) { opcion in
                    ChipSeleccionable(opcion.nombre, seleccionado: opcion == viewModel.categoria) {
                        viewModel.categoria = opcion
                    }
                }
            }
        }
    }

    /// "¿Quién pagó?" y las tarjetitas de cada roomie.
    private var seccionPagador: some View {
        VStack(alignment: .leading, spacing: 8) {
            etiqueta("¿Quién pagó?")
            NuevoGastoPagadorSelector(seleccionado: viewModel.pagadorElegido) { id in
                viewModel.pagadoPor = id
            }
        }
    }

    /// "Dividir entre", el modo de reparto y la tarjeta con la parte de cada quien.
    private var seccionDivision: some View {
        VStack(alignment: .leading, spacing: 12) {
            etiqueta("Dividir entre")
            SelectorSegmentado(opciones: NuevoGastoModo.allCases,
                               seleccion: $viewModel.modo,
                               deshabilitadas: [NuevoGastoModo.exactos]) { opcion in
                opcion.titulo
            }
            NuevoGastoDivisionCard(partes: viewModel.partes, excluidos: viewModel.excluidos) { id in
                viewModel.alternarParticipante(id)
            }
        }
    }

    /// Botones "Cancelar" y "Guardar" de la barra superior.
    @ToolbarContentBuilder
    private var barraDeHerramientas: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button("Cancelar") {
                dismiss()
            }
            .tint(Tema.tintaSecundaria)
        }
        ToolbarItem(placement: .confirmationAction) {
            Button(action: guardar) {
                Text("Guardar")
                    .fontWeight(.semibold)
            }
            .tint(Tema.verde)
            .disabled(!viewModel.esValido)
        }
    }

    /// Etiqueta gris pequeña sobre cada sección.
    private func etiqueta(_ texto: String) -> some View {
        Text(texto)
            .font(Tipografia.etiqueta)
            .foregroundStyle(Tema.tintaSecundaria)
    }

    // MARK: - Acciones

    /// Guarda y cierra la hoja; si el store rechaza el gasto, el ViewModel muestra la alerta.
    private func guardar() {
        if viewModel.guardar() {
            alGuardar()
            dismiss()
        }
    }

    /// Pone el cursor en el monto. Se espera a que termine de subir la hoja,
    /// porque antes de eso el teclado a veces no aparece.
    private func enfocarMonto() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            montoEnfocado = true
        }
    }
}

#Preview {
    let store = HogarStore.deEjemplo()
    return NuevoGastoView(store: store, alGuardar: {})
        .environmentObject(store)
}
