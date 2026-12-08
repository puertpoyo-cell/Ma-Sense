#if DEBUG
import Foundation
import SwiftData

/// 워치 스토어 스크린샷용 (DEBUG 전용). 실행 인자 `-seedSampleData`면 iCloud 대신 in-memory 저장소에 예시 처방·투약을 채운다.
/// `-route watch.condition`이면 마지막 투약을 16시간 전으로 두어 24시간 컨디션 체크가 열려 있게 한다.
/// 약물명·용량 수치·메모 없음 (COMPLIANCE.md 6). iPhone `SampleData`와 같은 모양(7주째, 펜 12개)
enum WatchScreenshotRoute: String {
    case root = "watch.root"
    case doseLog = "watch.doseLog"
    case condition = "watch.condition"
    case coach = "watch.coach"

    static let current: WatchScreenshotRoute? = {
        let arguments = ProcessInfo.processInfo.arguments
        guard let index = arguments.firstIndex(of: "-route"), arguments.indices.contains(index + 1) else { return nil }
        return WatchScreenshotRoute(rawValue: arguments[index + 1])
    }()

    static var seedsSampleData: Bool { ProcessInfo.processInfo.arguments.contains("-seedSampleData") }
}

enum WatchSampleData {
    static func container(models: [any PersistentModel.Type]) -> ModelContainer? {
        guard let container = try? ModelContainer(for: Schema(models), configurations: ModelConfiguration(isStoredInMemoryOnly: true)) else { return nil }
        let context = ModelContext(container)
        try? seed(into: context)
        return container
    }

    static func seed(into context: ModelContext, now: Date = Date(), calendar: Calendar = .current) throws {
        let today = calendar.startOfDay(for: now)
        let weekday: Int
        let hour: Int
        let minute: Int
        if WatchScreenshotRoute.current == .condition {
            let last = now.addingTimeInterval(-16 * 3_600)
            weekday = calendar.component(.weekday, from: last)
            hour = calendar.component(.hour, from: last)
            minute = 0
        } else {
            // 다음 투약은 내일 오후 8시 (D-1)
            weekday = calendar.component(.weekday, from: calendar.date(byAdding: .day, value: 1, to: today) ?? today)
            hour = 20
            minute = 0
        }
        let prescription = Prescription(
            startDate: calendar.date(byAdding: .day, value: -45, to: today) ?? today,
            penCount: 12,
            dosesPerPen: 1,
            scheduledWeekday: weekday,
            scheduledHour: hour,
            scheduledMinute: minute
        )
        try Prescription.activate(prescription, in: context)

        let sites: [BodySite] = [.abdomenUpperLeft, .abdomenUpperRight, .thighLeft, .thighRight, .abdomenLowerLeft, .abdomenLowerRight]
        let cycles = CycleRules.cycles(for: prescription.snapshot, doses: [], now: now, until: now, calendar: calendar)
        var sequence = 1
        for cycle in cycles where cycle.scheduledDate < now {
            let dose = Dose(administeredAt: cycle.scheduledDate, scheduledFor: cycle.scheduledDate, site: sites[cycle.index % sites.count], sequence: sequence)
            sequence += 1
            context.insert(dose)
            dose.prescription = prescription
        }
        try context.save()
    }
}
#endif
