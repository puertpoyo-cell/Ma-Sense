import Foundation

/// D53 건강 앱에서 읽은 그날의 걸음 수와 물 섭취. 숫자만 보이고 목표·평가는 없다.
/// 수면처럼 저장하지 않고 하루 카드를 그릴 때마다 읽는다 (iCloud·내보내기에 넣지 않음, D49)
struct HealthDayTotals: Equatable {
    /// 그날 걸음 수 합. 기록이 없으면 nil
    let steps: Int?
    /// 그날 물 섭취 합 (mL). 기록이 없으면 nil
    let waterMilliliters: Int?

    static let empty = HealthDayTotals(steps: nil, waterMilliliters: nil)

    var isEmpty: Bool { steps == nil && waterMilliliters == nil }
}

enum HealthDayRules {
    /// 건강 앱 합계 → 표시 값. 0이거나 없으면 nil (그리지 않는다). 물은 10 mL 단위로 반올림
    static func totals(steps: Double?, waterLiters: Double?) -> HealthDayTotals {
        let stepCount = steps.map { Int($0.rounded()) }.flatMap { $0 > 0 ? $0 : nil }
        let water = waterLiters.map { Int(($0 * 100).rounded()) * 10 }.flatMap { $0 > 0 ? $0 : nil }
        return HealthDayTotals(steps: stepCount, waterMilliliters: water)
    }

    /// 그날 0시부터 다음 날 0시까지
    static func dayInterval(for day: Date, calendar: Calendar) -> DateInterval {
        let start = calendar.startOfDay(for: day)
        return DateInterval(start: start, end: calendar.date(byAdding: .day, value: 1, to: start) ?? start.addingTimeInterval(86_400))
    }
}
