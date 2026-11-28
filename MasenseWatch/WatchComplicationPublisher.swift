import Foundation
import SwiftData
import WatchKit
import WidgetKit

/// D51 시계 화면 컴플리케이션에 보일 요약을 워치의 App Group에 쓴다 (iPhone 위젯과 같은 `WidgetSnapshot`, 같은 규칙).
/// 워치 앱이 열려 있을 때 기록이 바뀌면 다시 쓴다. 내용이 같으면 다시 그리지 않는다
enum WatchComplicationPublisher {
    private static var lastPublished: WidgetSnapshot?

    static func publish(prescription: PrescriptionSnapshot?, doses: [DoseSnapshot], allDoses: [DoseSnapshot], now: Date, calendar: Calendar) {
        let snapshot = WidgetRules.snapshot(prescription: prescription, doses: doses, allDoses: allDoses, now: now, calendar: calendar)
        var comparable = snapshot
        comparable.updatedAt = .distantPast
        guard comparable != lastPublished else { return }
        guard (try? snapshot.write()) != nil else { return }
        lastPublished = comparable
        WidgetCenter.shared.reloadAllTimelines()
    }
}

/// D52 백그라운드 새로 고침. 시스템이 정하는 때에 (대략 한 시간에 한 번까지) 깨워 준다
enum WatchComplicationRefresh {
    /// 다음에 깨워 달라고 청하는 간격
    static let interval: TimeInterval = 60 * 60

    static func scheduleNext(now: Date = .now) {
        WKApplication.shared().scheduleBackgroundRefresh(withPreferredDate: now.addingTimeInterval(interval), userInfo: nil) { _ in }
    }

    /// 저장소에서 읽어 요약을 다시 쓴다. iCloud 기록이 들어올 틈을 잠깐 준 뒤 한 번 더
    @MainActor
    static func run(calendar: Calendar = .current) async {
        publishNow(calendar: calendar)
        try? await Task.sleep(for: .seconds(6))
        publishNow(calendar: calendar)
    }

    @MainActor
    static func publishNow(calendar: Calendar = .current) {
        let context = WatchStore.shared.mainContext
        let prescriptions = (try? context.fetch(FetchDescriptor<Prescription>())) ?? []
        let active = prescriptions.first { $0.isActive }
        let allDoses = (try? context.fetch(FetchDescriptor<Dose>())) ?? []
        WatchComplicationPublisher.publish(
            prescription: active?.snapshot,
            doses: active?.doseSnapshots ?? [],
            allDoses: allDoses.map(\.snapshot),
            now: .now,
            calendar: calendar
        )
    }
}
