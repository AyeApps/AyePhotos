import Foundation
import Observation

/// Modelo para la pantalla de Estadísticas.
/// Las decisiones y estadísticas históricas se leen en vivo desde `DecisionStore` y `AppModel`.
/// El tamaño en bytes de pendientes y de Por borrar, junto con el almacenamiento del dispositivo,
/// se calculan de forma asíncrona fuera del hilo principal.
@Observable
@MainActor
final class StatsModel {
    private(set) var pendingBytes: Int64?
    private(set) var flaggedBytes: Int64?
    private(set) var storage: DeviceStorage?
    private(set) var isCalculating = false

    @ObservationIgnored private var calculationTask: Task<Void, Never>?

    init(pendingBytes: Int64? = nil, flaggedBytes: Int64? = nil, storage: DeviceStorage? = nil) {
        self.pendingBytes = pendingBytes
        self.flaggedBytes = flaggedBytes
        self.storage = storage ?? DeviceStorage.current()
    }

    /// Recalcula los tamaños en bytes y el almacenamiento del teléfono.
    /// Si hay un cálculo previo en curso, se cancela de inmediato.
    /// Conserva los valores anteriores hasta que llegan los nuevos para evitar parpadeos.
    func calculate(library: PhotoLibrary, decisions: DecisionStore) async {
        calculationTask?.cancel()

        isCalculating = true

        let task = Task {
            if Task.isCancelled { return }

            let allIDs = library.allIDs
            let pendingIDs = allIDs.filter { decisions.decision(for: $0) == nil }
            let flaggedIDs = decisions.ids(.flagged)

            if Task.isCancelled { return }

            async let pendingTotal = AssetBytes.total(of: pendingIDs)
            async let flaggedTotal = AssetBytes.total(of: flaggedIDs)
            let currentStorage = DeviceStorage.current()

            let (pBytes, fBytes) = await (pendingTotal, flaggedTotal)

            if Task.isCancelled { return }

            self.pendingBytes = pBytes
            self.flaggedBytes = fBytes
            self.storage = currentStorage
            self.isCalculating = false
        }

        calculationTask = task
        await task.value
    }

    func cancelCalculation() {
        calculationTask?.cancel()
        calculationTask = nil
        isCalculating = false
    }
}
