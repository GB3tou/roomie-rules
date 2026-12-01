import SwiftUI

/// Bloque de Modo Compras: invita a activarlo, muestra que yo estoy de compras
/// o avisa que otro roomie está en el súper.
struct HogarModoComprasCard: View {
    @ObservedObject var viewModel: HogarViewModel

    var body: some View {
        VStack(spacing: 12) {
            if let modo = viewModel.modoCompras {
                if viewModel.estoyDeCompras {
                    tarjetaActiva(modo)
                } else {
                    avisoDeOtro(modo)
                    tarjetaInvitacion
                }
            } else {
                tarjetaInvitacion
            }
        }
        .alert("¿A qué súper vas?", isPresented: $viewModel.pidiendoLugar) {
            TextField("Ej. Walmart Universidad", text: $viewModel.lugar)
            Button("Activar") {
                viewModel.activarModoCompras()
            }
            Button("Cancelar", role: .cancel) { }
        } message: {
            Text("Es opcional. Tus roomies verán a dónde fuiste.")
        }
    }

    // MARK: - Nadie de compras

    private var tarjetaInvitacion: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top, spacing: 14) {
                IconoCuadrado(simbolo: "cart", fondo: Tema.amarilloSuave, color: Tema.amarillo)
                VStack(alignment: .leading, spacing: 4) {
                    Text("¿Vas al súper?")
                        .font(Tipografia.tituloTarjeta)
                        .foregroundStyle(Tema.tinta)
                    Text("Activa Modo Compras y avisamos a tus roomies para que agreguen lo que falte.")
                        .font(Tipografia.cuerpo)
                        .foregroundStyle(Tema.tintaSecundaria)
                }
            }
            Button("Activar Modo Compras") {
                viewModel.pidiendoLugar = true
            }
            .buttonStyle(EstiloBotonOscuro())
        }
        .tarjeta()
    }

    // MARK: - Yo estoy de compras

    private func tarjetaActiva(_ modo: ModoCompras) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top, spacing: 14) {
                IconoCuadrado(simbolo: "cart", fondo: Tema.verdeSuave, color: Tema.verde)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Modo Compras activo")
                        .font(Tipografia.tituloTarjeta)
                        .foregroundStyle(Tema.tinta)
                    Text(viewModel.textoActivo(modo))
                        .font(Tipografia.cuerpo)
                        .foregroundStyle(Tema.tintaSecundaria)
                    Text(viewModel.textoDesde(modo))
                        .font(Tipografia.secundario)
                        .foregroundStyle(Tema.tintaSecundaria)
                }
            }
            Button("Terminar compras") {
                viewModel.terminarModoCompras()
            }
            .buttonStyle(EstiloBotonOscuro())
        }
        .tarjeta()
    }

    // MARK: - Otro roomie de compras

    private func avisoDeOtro(_ modo: ModoCompras) -> some View {
        HStack(spacing: 12) {
            if let roomie = viewModel.quienCompra(modo) {
                AvatarView(usuario: roomie, tamano: 40)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(viewModel.tituloDeOtro(modo))
                    .font(Tipografia.cuerpoFuerte)
                    .foregroundStyle(Tema.tinta)
                Text(viewModel.detalleDeOtro(modo))
                    .font(Tipografia.secundario)
                    .foregroundStyle(Tema.tintaSecundaria)
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: Tema.radioTarjeta, style: .continuous)
                .fill(Tema.amarilloSuave)
        )
    }
}

#Preview {
    ScrollView {
        HogarModoComprasCard(viewModel: HogarViewModel(store: HogarStore.deEjemplo()))
            .padding(Tema.margen)
    }
    .background(Tema.fondo)
}
