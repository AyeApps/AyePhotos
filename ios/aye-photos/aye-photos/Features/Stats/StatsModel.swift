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

    init() {
        self.storage = DeviceStorage.current()
    }

    /// Recalcula los tamaños en bytes y el almacenamiento del teléfono.
    /// Si hay un cálculo previo en curso, se cancela de inmediato.
    func calculate(library: PhotoLibrary, decisions: DecisionStore) async {
        calculationTask?.cancel()

        isCalculating = true
        pendingBytes = nil
        flaggedBytes = nil

        let task = Task {
            let allIDs = library.allIDs
            let pendingIDs = allIDs.filter { decisions.decision(for: $0) == nil }
            let flaggedIDs = decisions.ids(.flagged)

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
