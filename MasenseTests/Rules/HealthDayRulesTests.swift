import Foundation
import Testing

@testable import Masense

// D53 그날 걸음 수·물 섭취 (건강 앱에서 읽기만, 숫자만)
struct HealthDayRulesTests {
    @Test func totalsDropZerosAndRoundWater() {
        #expect(HealthDayRules.totals(steps: 8239.6, waterLiters: 1.204) == HealthDayTotals(steps: 8240, waterMilliliters: 1200))
        #expect(HealthDayRules.totals(steps: 0, waterLiters: nil) == .empty)
        #expect(HealthDayRules.totals(steps: nil, waterLiters: 0.25).waterMilliliters == 250)
        #expect(HealthDayTotals.empty.isEmpty)
    }

    @Test func dayIntervalIsMidnightToMidnight() {
        let interval = HealthDayRules.dayInterval(for: TestCalendar.date(2026, 11, 20, 15, 30), calendar: TestCalendar.seoul)
        #expect(interval.start == TestCalendar.date(2026, 11, 20))
        #expect(interval.end == TestCalendar.date(2026, 11, 21))
    }

    // D53 매운맛 설정 맞추기: 다른 기기에서 온 값이 알 수 있는 값이고 지금과 다를 때만 받아들인다
    @Test func toneSyncAcceptsOnlyKnownDifferentValues() {
        #expect(CoachToneSync.incoming(remote: "spicy", local: "mild") == "spicy")
        #expect(CoachToneSync.incoming(remote: "spicy", local: "spicy") == nil)
        #expect(CoachToneSync.incoming(remote: "unknown", local: "mild") == nil)
        #expect(CoachToneSync.incoming(remote: nil, local: "mild") == nil)
    }
}
