import AppIntents
import WidgetKit

/// D51 위젯의 "투약 기록" 버튼. 누른 시각을 App Group에 남기고 위젯 요약을 "기록 완료"로 바꾼다.
/// `LiveActivityIntent`라 시스템이 앱 프로세스에서 돌리면 `QuickLogBridge.drain`이 바로 저장소에 넣고 알림을 다시 맞춘다.
/// 위젯 프로세스에서 돌면 남겨 둔 시각을 앱이 다음에 깨어날 때 넣는다. 약 이름·용량 없음 (COMPLIANCE.md)
struct QuickLogDoseIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "intent.logDose.title"
    static let isDiscoverable = false

    func perform() async throws -> some IntentResult {
        let now = Date()
        QuickLogQueue.append(now)
        let previous = WidgetSnapshot.read()
        // D52: 10분 동안 위젯에서 되돌릴 수 있게 누르기 전 모습을 남긴다
        QuickLogUndoState(loggedAt: now, previous: previous).write()
        if let previous {
            try? previous.afterQuickLog(at: now, calendar: .current).write()
        }
        if let drain = QuickLogBridge.drain {
            await drain()
        }
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

/// D52 위젯의 "되돌리기". 방금 누른 기록만, 누른 뒤 10분 안에. 앱이 그 기록을 저장소에서 지운다
/// (부위를 이미 넣었으면 지우지 않는다, `QuickLogService.drain`)
struct UndoQuickLogIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "intent.undoLogDose.title"
    static let isDiscoverable = false

    func perform() async throws -> some IntentResult {
        guard let state = QuickLogUndoState.read(), state.isActive(at: Date()) else {
            QuickLogUndoState.clear()
            return .result()
        }
        QuickLogUndoState.clear()
        QuickLogQueue.appendUndo(state.loggedAt)
        if let drain = QuickLogBridge.drain {
            await drain()
        } else {
            // 앱이 아직 깨어나지 않았다: 위젯을 누르기 전 모습으로. 앱이 깨어나면 넣었다가 바로 지운다
            try? state.previous?.write()
        }
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

/// 앱이 시작할 때 채운다. 위젯 확장에서는 비어 있다
enum QuickLogBridge {
    static var drain: (() async -> Void)?
}
