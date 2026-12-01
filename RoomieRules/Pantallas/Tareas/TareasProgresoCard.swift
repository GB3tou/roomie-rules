import SwiftUI

/// Tarjeta de arriba de Tareas: "1 de 5 listas" y una barra con el avance de la semana.
struct TareasProgresoCard: View {
    /// Ej. "1 de 5 listas".
    let textoAvance: String
    /// Avance de 0 a 1.
    let proporcion: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text(textoAvance)
                    .font(Tipografia.tituloTarjeta)
                    .fontWeight(.bold)
                    .foregroundStyle(Tema.tinta)
                Spacer(minLength: 8)
                Text("La rotación cambia el lunes")
                    .font(Tipografia.secundario)
                    .foregroundStyle(Tema.tintaSecundaria)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            barra
        }
        .tarjeta(relleno: 20)
        .accessibilityElement(children: .combine)
    }

    /// Barra: pista gris con el avance en verde; se anima al cambiar.
    private var barra: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Tema.pista)
                Capsule()
                    .fill(Tema.verde)
                    .frame(width: proxy.size.width * CGFloat(proporcion))
            }
        }
        .frame(height: 8)
        .animation(.easeInOut(duration: 0.3), value: proporcion)
    }
}

#Preview {
    TareasProgresoCard(textoAvance: "1 de 5 listas", proporcion: 0.2)
        .padding(Tema.margen)
        .background(Tema.fondo)
}
