import SwiftUI

/// Pantalla de Estadísticas: espacio liberado, estado del teléfono, fotos revisadas y datos curiosos.
struct StatsView: View {
    @State private var model = StatsModel()
    @Environment(AppModel.self) private var appModel
    @Environment(PhotoLibrary.self) private var library
    @Environment(DecisionStore.self) private var decisions
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    @ScaledMetric(relativeTo: .subheadline) private var barHeight: CGFloat = 14

    private var stats: LifetimeStats {
        decisions.stats
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.section) {
                    FirstStepsCard()
                    heroCard
                    phoneStorageSection
                    progressSection
                    curiousDataSection
                }
                .padding(.horizontal, Spacing.xl)
                .padding(.vertical, Spacing.xl)
            }
            .background(Color.canvasBackground)
            .navigationTitle("Estadísticas")
            .refreshable {
                await model.calculate(library: library, decisions: decisions)
            }
            .task(id: library.revision) {
                await model.calculate(library: library, decisions: decisions)
            }
        }
    }

    // MARK: - Tarjeta protagonista

    @ViewBuilder
    private var heroCard: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            if stats.deletedBytes > 0 {
                Text("Espacio liberado")
                    .font(.subheadline.weight(.heavy))
                    .foregroundStyle(.accentTextDeep)
                Text(Bytes.format(stats.deletedBytes))
                    .font(.largeTitle.weight(.heavy))
                    .monospacedDigit()
                    .foregroundStyle(.inkPrimary)
                if let fun = funEquivalence(for: stats.deletedBytes) {
                    Text(fun)
                        .font(.callout)
                        .foregroundStyle(.inkOnSoft)
                }
            } else {
                Text("Aún no hay espacio liberado")
                    .font(.headline.weight(.heavy))
                    .foregroundStyle(.accentTextDeep)
                Text("Al borrar las fotos de Por borrar, aquí aparece el espacio recuperado.")
                    .font(.callout)
                    .foregroundStyle(.inkOnSoft)
            }
        }
        .softCard()
    }

    private func funEquivalence(for bytes: Int64) -> String? {
        let videoMinutes = Bytes.Equivalent.videoMinutes4K.count(in: bytes)
        if videoMinutes >= 1 {
            let countFormatted = videoMinutes.formatted(.number.locale(Locale(identifier: "es_MX")))
            return videoMinutes == 1
                ? "Equivale a 1 minuto de video en 4K"
                : "Equivale a \(countFormatted) minutos de video en 4K"
        }

        let apps = Bytes.Equivalent.apps.count(in: bytes)
        if apps >= 1 {
            let countFormatted = apps.formatted(.number.locale(Locale(identifier: "es_MX")))
            return apps == 1
                ? "Equivale a 1 app"
                : "Equivale a \(countFormatted) apps"
        }

        let songs = Bytes.Equivalent.songs.count(in: bytes)
        if songs >= 1 {
            let countFormatted = songs.formatted(.number.locale(Locale(identifier: "es_MX")))
            return songs == 1
                ? "Equivale a 1 canción"
                : "Equivale a \(countFormatted) canciones"
        }

        return nil
    }

    // MARK: - Sección: El teléfono

    @ViewBuilder
    private var phoneStorageSection: some View {
        if let storage = model.storage {
            VStack(alignment: .leading, spacing: Spacing.md) {
                Text("El teléfono")
                    .sectionTitleStyle()

                VStack(spacing: Spacing.sm) {
                    storageBar(storage: storage)
                    storageUsageLabels(storage: storage)
                }

                RowGroup {
                    StorageRow(
                        title: "Fotos por revisar",
                        bytes: model.pendingBytes
                    )
                    StorageRow(
                        title: "En Por borrar ahora",
                        bytes: model.flaggedBytes,
                        chipText: (model.flaggedBytes ?? 0) > 0 ? "Se puede liberar" : nil
                    )
                }
            }
        }
    }

    private func storageBar(storage: DeviceStorage) -> some View {
        GeometryReader { proxy in
            let totalWidth = proxy.size.width
            let fraction = max(0.0, min(1.0, storage.usedFraction))
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(.neutralSoft)
                Capsule()
                    .fill(.accentFill)
                    .frame(width: max(0, totalWidth * fraction))
            }
        }
        .frame(height: barHeight)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Almacenamiento: \(Int((storage.usedFraction * 100).rounded())) % usado")
    }

    @ViewBuilder
    private func storageUsageLabels(storage: DeviceStorage) -> some View {
        if dynamicTypeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text("Usado \(Bytes.format(storage.usedBytes))")
                    .font(.subheadline)
                    .foregroundStyle(.inkSecondary)
                Text("Libre \(Bytes.format(storage.availableBytes))")
                    .font(.subheadline.weight(.heavy))
                    .foregroundStyle(.inkPrimary)
            }
        } else {
            HStack {
                Text("Usado \(Bytes.format(storage.usedBytes))")
                    .font(.subheadline)
                    .foregroundStyle(.inkSecondary)
                Spacer()
                Text("Libre \(Bytes.format(storage.availableBytes))")
                    .font(.subheadline.weight(.heavy))
                    .foregroundStyle(.inkPrimary)
            }
        }
    }

    // MARK: - Sección: Avance

    private var progressSection: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text("Avance")
                .sectionTitleStyle()

            RowGroup {
                StatRow(
                    title: "Fotos eliminadas",
                    value: stats.deletedCount.formatted(.number.locale(Locale(identifier: "es_MX"))),
                    systemImage: "trash",
                    tone: .danger
                )
                StatRow(
                    title: "Fotos que se quedan",
                    value: decisions.count(.kept).formatted(.number.locale(Locale(identifier: "es_MX"))),
                    systemImage: "heart.fill",
                    tone: .success
                )
                StatRow(
                    title: "Fotos en Por borrar",
                    value: decisions.count(.flagged).formatted(.number.locale(Locale(identifier: "es_MX"))),
                    systemImage: "xmark",
                    tone: .warning
                )
                StatRow(
                    title: "Rescatadas de Por borrar",
                    value: stats.rescuedCount.formatted(.number.locale(Locale(identifier: "es_MX"))),
                    systemImage: "lifepreserver",
                    tone: .success
                )
                StatRow(
                    title: "Pendientes por revisar",
                    value: appModel.pendingCount.formatted(.number.locale(Locale(identifier: "es_MX"))),
                    systemImage: "rectangle.stack",
                    tone: .neutral
                )
                StatRow(
                    title: "Revisado",
                    value: "\(Int((appModel.reviewedFraction * 100).rounded())) %",
                    systemImage: "chart.pie",
                    tone: .accent
                )
            }
        }
    }

    // MARK: - Sección: Datos curiosos

    private var curiousDataSection: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text("Datos curiosos")
                .sectionTitleStyle()

            RowGroup {
                StatRow(
                    title: "Swipes en total",
                    value: stats.swipeCount.formatted(.number.locale(Locale(identifier: "es_MX"))),
                    systemImage: "hand.draw",
                    tone: .neutral
                )
                StatRow(
                    title: "Swipes hoy",
                    value: decisions.swipesToday.formatted(.number.locale(Locale(identifier: "es_MX"))),
                    systemImage: "sun.max",
                    tone: .warning
                )
                if decisions.streakDays > 0 {
                    StatRow(
                        title: "Racha",
                        value: decisions.streakDays == 1 ? "1 día" : "\(decisions.streakDays) días",
                        systemImage: "flame",
                        tone: .warning
                    )
                }
                if stats.biggestCleanupBytes > 0 {
                    StatRow(
                        title: "Limpieza más grande",
                        value: Bytes.format(stats.biggestCleanupBytes),
                        systemImage: "sparkles",
                        tone: .accent
                    )
                }
                if stats.swipeCount > 0 {
                    let keptPct = Int((Double(stats.keptSwipes) / Double(stats.swipeCount) * 100).rounded())
                    StatRow(
                        title: "Fotos conservadas",
                        value: "\(keptPct) %",
                        systemImage: "heart.text.square",
                        tone: .success,
                        accessibilityValueDescription: "Se conserva el \(keptPct) % de las fotos revisadas"
                    )
                }
                if let firstSwipeAt = stats.firstSwipeAt {
                    StatRow(
                        title: "Limpiando desde",
                        value: firstSwipeAt.formatted(Date.FormatStyle(date: .long, time: .omitted, locale: Locale(identifier: "es_MX"))),
                        systemImage: "calendar",
                        tone: .neutral
                    )
                }
            }
        }
    }
}

// MARK: - Tonos de fila

enum StatTone {
    case success
    case warning
    case danger
    case accent
    case neutral

    var background: Color {
        switch self {
        case .success: .successSoft
        case .warning: .warningSoft
        case .danger: .dangerSoft
        case .accent: .accentSoft
        case .neutral: .neutralSoft
        }
    }

    var foreground: Color {
        switch self {
        case .success: .successText
        case .warning: .warningText
        case .danger: .dangerText
        case .accent: .accentTextDeep
        case .neutral: .inkSecondary
        }
    }
}

// MARK: - Componentes de fila

struct StatRow: View {
    let title: String
    let value: String
    let systemImage: String
    let tone: StatTone
    var accessibilityValueDescription: String? = nil

    @ScaledMetric(relativeTo: .body) private var iconBoxSize: CGFloat = 32
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    HStack(spacing: Spacing.md) {
                        iconView
                        Text(title)
                            .font(.body)
                            .foregroundStyle(.inkPrimary)
                    }
                    Text(value)
                        .font(.headline.weight(.heavy))
                        .monospacedDigit()
                        .foregroundStyle(.inkPrimary)
                }
            } else {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: Spacing.md) {
                        iconView
                        Text(title)
                            .font(.body)
                            .foregroundStyle(.inkPrimary)
                        Spacer(minLength: Spacing.sm)
                        Text(value)
                            .font(.headline.weight(.heavy))
                            .monospacedDigit()
                            .foregroundStyle(.inkPrimary)
                            .multilineTextAlignment(.trailing)
                    }
                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        HStack(spacing: Spacing.md) {
                            iconView
                            Text(title)
                                .font(.body)
                                .foregroundStyle(.inkPrimary)
                        }
                        Text(value)
                            .font(.headline.weight(.heavy))
                            .monospacedDigit()
                            .foregroundStyle(.inkPrimary)
                    }
                }
            }
        }
        .padding(.horizontal, Spacing.lg)
        .padding(.vertical, Spacing.md)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityValueDescription ?? "\(title): \(value)")
    }

    private var iconView: some View {
        Image(systemName: systemImage)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(tone.foreground)
            .frame(width: iconBoxSize, height: iconBoxSize)
            .background(tone.background, in: .rect(cornerRadius: Radius.segmentInner))
            .accessibilityHidden(true)
    }
}

struct StorageRow: View {
    let title: String
    let bytes: Int64?
    var chipText: String? = nil

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Text(title)
                        .font(.body)
                        .foregroundStyle(.inkPrimary)
                    valueView
                }
            } else {
                ViewThatFits(in: .horizontal) {
                    HStack {
                        Text(title)
                            .font(.body)
                            .foregroundStyle(.inkPrimary)
                        Spacer(minLength: Spacing.sm)
                        valueView
                    }
                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        Text(title)
                            .font(.body)
                            .foregroundStyle(.inkPrimary)
                        valueView
                    }
                }
            }
        }
        .padding(.horizontal, Spacing.lg)
        .padding(.vertical, Spacing.md)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var valueView: some View {
        if let bytes {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Spacing.sm) {
                    if let chipText {
                        Chip(chipText, tone: .flagged)
                    }
                    Text(Bytes.format(bytes))
                        .font(.headline.weight(.heavy))
                        .monospacedDigit()
                        .foregroundStyle(.inkPrimary)
                }
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    if let chipText {
                        Chip(chipText, tone: .flagged)
                    }
                    Text(Bytes.format(bytes))
                        .font(.headline.weight(.heavy))
                        .monospacedDigit()
                        .foregroundStyle(.inkPrimary)
                }
            }
        } else {
            Text("Calculando…")
                .font(.subheadline)
                .foregroundStyle(.inkMuted)
        }
    }
}

// MARK: - Previews

#Preview("Con datos") {
    StatsView()
        .appEnvironment(.preview())
}

#Preview("Sin datos") {
    StatsView()
        .appEnvironment(.preview(pending: 0, kept: 0, flagged: 0, stats: LifetimeStats()))
}

#Preview("Accesibilidad") {
    StatsView()
        .appEnvironment(.preview())
        .dynamicTypeSize(.accessibility3)
}
