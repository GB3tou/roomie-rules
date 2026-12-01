import Combine

extension HogarStore {
    /// Avisa a `publicador` (el `objectWillChange` de un ViewModel) cada vez que cambia el store.
    /// Así la vista que observa al ViewModel se redibuja cuando cambian los datos del depa.
    ///
    /// Se guarda lo que regresa en el ViewModel: el aviso dura lo que dure esa suscripción.
    func reenviarCambios(a publicador: ObservableObjectPublisher) -> AnyCancellable {
        objectWillChange.sink { [weak publicador] _ in
            publicador?.send()
        }
    }
}
