import Foundation
import Testing

@testable import Masense

// R33 평가 요청: 첫 리포트 내보내기 다음 날부터 한 번
struct ReviewPromptRulesTests {
    private let calendar = TestCalendar.seoul

    @Test func neverBeforeFirstExport() {
        #expect(!ReviewPromptRules.shouldRequest(firstExportAt: nil, alreadyRequested: false, now: TestCalendar.date(2026, 12, 10, 9), calendar: calendar))
    }

    @Test func notOnTheSameDayAsExport() {
        let exported = TestCalendar.date(2026, 12, 10, 9)
        #expect(!ReviewPromptRules.shouldRequest(firstExportAt: exported, alreadyRequested: false, now: TestCalendar.date(2026, 12, 10, 23, 30), calendar: calendar))
    }

    @Test func fromTheNextCalendarDay() {
        let exported = TestCalendar.date(2026, 12, 10, 23)
        #expect(ReviewPromptRules.shouldRequest(firstExportAt: exported, alreadyRequested: false, now: TestCalendar.date(2026, 12, 11, 0, 30), calendar: calendar))
        #expect(ReviewPromptRules.shouldRequest(firstExportAt: exported, alreadyRequested: false, now: TestCalendar.date(2026, 12, 30, 9), calendar: calendar))
    }

    @Test func onlyOnce() {
        let exported = TestCalendar.date(2026, 12, 10, 9)
        #expect(!ReviewPromptRules.shouldRequest(firstExportAt: exported, alreadyRequested: true, now: TestCalendar.date(2026, 12, 12, 9), calendar: calendar))
    }
}

// B3 저장: 첫 내보내기만 남기고, 한 번 물으면 다시 묻지 않는다
struct ReviewPromptServiceTests {
    @Test func remembersFirstExportAndAsksOnce() throws {
        let suite = "review-test-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let calendar = TestCalendar.seoul

        #expect(!ReviewPromptService.consumeIfDue(now: TestCalendar.date(2026, 12, 10, 9), calendar: calendar, defaults: defaults))
        ReviewPromptService.noteReportExported(now: TestCalendar.date(2026, 12, 10, 9), defaults: defaults)
        // 두 번째 내보내기는 첫 날짜를 바꾸지 않는다
        ReviewPromptService.noteReportExported(now: TestCalendar.date(2026, 12, 11, 9), defaults: defaults)
        #expect(!ReviewPromptService.consumeIfDue(now: TestCalendar.date(2026, 12, 10, 22), calendar: calendar, defaults: defaults))
        #expect(ReviewPromptService.consumeIfDue(now: TestCalendar.date(2026, 12, 11, 8), calendar: calendar, defaults: defaults))
        #expect(!ReviewPromptService.consumeIfDue(now: TestCalendar.date(2026, 12, 12, 8), calendar: calendar, defaults: defaults))
    }
}
