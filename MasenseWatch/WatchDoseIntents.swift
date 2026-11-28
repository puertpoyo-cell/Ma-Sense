import AppIntents
import SwiftData

/// D53 워치에서 Siri·단축어 "투약 기록". iPhone과 같은 규칙(`QuickLogRules`)으로 워치 저장소에 넣고 iCloud로 넘긴다.
/// 부위 기록 없음으로 넣는다. 문구에 약 이름·용량 없음 (COMPLIANCE.md)
struct WatchLogDoseIntent: AppIntent {
    static let title: LocalizedStringResource = "intent.logDose.title"
    static let description = IntentDescription("intent.logDose.description")
    static let openAppWhenRun = false

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let outcome = QuickLogService.log(in: WatchStore.shared.mainContext, at: Date(), calendar: .current)
        if case .log = outcome {
            WatchComplicationRefresh.publishNow()
        }
        return .result(dialog: IntentDialog(stringLiteral: QuickLogService.message(for: outcome)))
    }
}

/// D53 워치에서 "다음 투약 언제"
struct WatchNextDoseIntent: AppIntent {
    static let title: LocalizedStringResource = "intent.nextDose.title"
    static let description = IntentDescription("intent.nextDose.description")
    static let openAppWhenRun = false

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let context = WatchStore.shared.mainContext
        let now = Date()
        let prescription = try? Prescription.active(in: context)
        let allDoses = ((try? context.fetch(FetchDescriptor<Dose>())) ?? []).map(\.snapshot)
        let snapshot = WidgetRules.snapshot(
            prescription: prescription?.snapshot,
            doses: prescription?.doseSnapshots ?? [],
            allDoses: allDoses,
            now: now,
            calendar: .current
        )
        return .result(dialog: IntentDialog(stringLiteral: QuickLogService.nextDoseMessage(snapshot: snapshot, now: now, calendar: .current)))
    }
}

/// 한국어 문구는 `MasenseWatch/AppShortcuts.xcstrings` (iPhone 앱과 같은 문구)
struct MasenseWatchShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: WatchLogDoseIntent(),
            phrases: [
                "Log a dose in \(.applicationName)",
                "Record my dose with \(.applicationName)",
            ],
            shortTitle: "intent.logDose.title",
            systemImageName: "plus.circle"
        )
        AppShortcut(
            intent: WatchNextDoseIntent(),
            phrases: [
                "When is my next dose in \(.applicationName)",
                "Next dose in \(.applicationName)",
            ],
            shortTitle: "intent.nextDose.title",
            systemImageName: "calendar"
        )
    }
}
