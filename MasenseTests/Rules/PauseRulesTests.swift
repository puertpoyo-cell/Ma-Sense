import Foundation
import Testing

@testable import Masense

// RULES.md R29 치료 쉬는 중·끝냄 (D54)
struct PauseRulesTests {
    private let calendar = TestCalendar.seoul

    /// 목요일 20:00, 2026-10-16(금) 시작, 12회차. 마디 예정 10-22, 10-29, 11-05, 11-12, 11-19 …
    private func prescription(pauses: [PauseSnapshot], totalDoses: Int = 12) -> PrescriptionSnapshot {
        PrescriptionSnapshot(
            startDate: TestCalendar.date(2026, 10, 16, 9),
            scheduledWeekday: 5,
            scheduledHour: 20,
            scheduledMinute: 0,
            totalDoses: totalDoses,
            pauses: pauses
        )
    }

    private func dose(_ day: Date, sequence: Int) -> DoseSnapshot {
        DoseSnapshot(administeredAt: day, scheduledFor: day, site: .abdomenUpperLeft, sequence: sequence)
    }

    @Test func pauseCoversHalfOpenRange() {
        let pause = PauseSnapshot(start: TestCalendar.date(2026, 11, 1), end: TestCalendar.date(2026, 11, 8))
        #expect(pause.covers(TestCalendar.date(2026, 11, 1)))
        #expect(pause.covers(TestCalendar.date(2026, 11, 7, 23)))
        #expect(!pause.covers(TestCalendar.date(2026, 11, 8)))
        #expect(!pause.covers(TestCalendar.date(2026, 10, 31, 23)))
        #expect(PauseSnapshot(start: TestCalendar.date(2026, 11, 1)).covers(TestCalendar.date(2027, 1, 1)))
    }

    @Test func activeIsOnlyOpenPauseThatHasStarted() {
        let ended = PauseSnapshot(start: TestCalendar.date(2026, 10, 1), end: TestCalendar.date(2026, 10, 10))
        let open = PauseSnapshot(start: TestCalendar.date(2026, 11, 1))
        let now = TestCalendar.date(2026, 11, 5)
        #expect(PauseRules.active(at: now, in: [ended, open]) == open)
        #expect(PauseRules.active(at: now, in: [ended]) == nil)
        #expect(PauseRules.active(at: TestCalendar.date(2026, 10, 30), in: [open]) == nil)
    }

    /// 쉬었던 주(예정일이 쉬는 기간 안)는 누락으로 세지 않는다. 다시 시작한 뒤의 마디는 평소대로
    @Test func pausedPastWeeksAreNotMissed() {
        let pause = PauseSnapshot(start: TestCalendar.date(2026, 11, 3), end: TestCalendar.date(2026, 11, 17, 9))
        let p = prescription(pauses: [pause])
        let doses = [dose(TestCalendar.date(2026, 10, 22, 20), sequence: 1), dose(TestCalendar.date(2026, 10, 29, 20), sequence: 2)]
        let now = TestCalendar.date(2026, 11, 20, 12)

        let cycles = CycleRules.cycles(for: p, doses: doses, now: now, until: now, calendar: calendar)
        #expect(cycles.map(\.isPaused) == [false, false, true, true, false])
        #expect(CycleRules.missedCycles(cycles: cycles, doses: doses, now: now).isEmpty)

        let all = CycleRules.cycles(for: p, doses: doses, now: now, until: .distantFuture, calendar: calendar)
        guard case let .overdue(current, _)? = CycleRules.nextDose(cycles: all, doses: doses, now: now, pauses: p.pauses) else {
            Issue.record("다시 시작한 뒤 이번 마디는 평소대로")
            return
        }
        #expect(current.scheduledDate == TestCalendar.date(2026, 11, 19, 20))
    }

    /// 쉬는 기간이 없으면 같은 주가 누락 (비교용)
    @Test func sameWeeksAreMissedWithoutPause() {
        let p = prescription(pauses: [])
        let doses = [dose(TestCalendar.date(2026, 10, 22, 20), sequence: 1), dose(TestCalendar.date(2026, 10, 29, 20), sequence: 2)]
        let now = TestCalendar.date(2026, 11, 20, 12)
        let cycles = CycleRules.cycles(for: p, doses: doses, now: now, until: now, calendar: calendar)
        #expect(CycleRules.missedCycles(cycles: cycles, doses: doses, now: now).count == 2)
    }

    /// 지금 쉬는 중: 이번 마디까지만 만들고(쉼 표시) 앞으로 올 마디는 만들지 않는다. 다음 투약은 `.paused`
    @Test func activePauseStopsFutureCycles() {
        let pause = PauseSnapshot(start: TestCalendar.date(2026, 10, 27))
        let p = prescription(pauses: [pause])
        let doses = [dose(TestCalendar.date(2026, 10, 22, 20), sequence: 1)]
        let now = TestCalendar.date(2026, 11, 10, 12)

        let cycles = CycleRules.cycles(for: p, doses: doses, now: now, until: .distantFuture, calendar: calendar)
        #expect(cycles.count == 3)
        #expect(cycles.map(\.isPaused) == [false, true, true])
        #expect(CycleRules.missedCycles(cycles: cycles, doses: doses, now: now).isEmpty)
        #expect(CycleRules.nextDose(cycles: cycles, doses: doses, now: now, pauses: p.pauses) == .paused(pause))
        #expect(PrescriptionRules.exhaustionEstimate(p: p, doses: doses, now: now, calendar: calendar) == nil)
    }

    /// 이번 마디를 기록한 뒤 쉬어도 다음 예정은 보이지 않는다
    @Test func pausedEvenWhenCurrentWeekIsRecorded() {
        let pause = PauseSnapshot(start: TestCalendar.date(2026, 10, 23), endsTreatment: true)
        let p = prescription(pauses: [pause])
        let doses = [dose(TestCalendar.date(2026, 10, 22, 20), sequence: 1)]
        let now = TestCalendar.date(2026, 10, 24, 9)
        let cycles = CycleRules.cycles(for: p, doses: doses, now: now, until: .distantFuture, calendar: calendar)
        #expect(cycles.count == 1)
        #expect(CycleRules.nextDose(cycles: cycles, doses: doses, now: now, pauses: p.pauses) == .paused(pause))
    }

    /// 쉬는 중에도 기록한 마디는 평소대로 회차를 쓴다
    @Test func doseDuringPauseStillCounts() {
        let pause = PauseSnapshot(start: TestCalendar.date(2026, 10, 27))
        let p = prescription(pauses: [pause])
        let doses = [dose(TestCalendar.date(2026, 10, 22, 20), sequence: 1), dose(TestCalendar.date(2026, 10, 29, 21), sequence: 2)]
        let now = TestCalendar.date(2026, 10, 30, 9)
        let cycles = CycleRules.cycles(for: p, doses: doses, now: now, until: .distantFuture, calendar: calendar)
        #expect(cycles.map(\.isPaused) == [false, false])
        #expect(PrescriptionRules.remainingDoses(p: p, doses: doses) == 10)
    }

    /// 쉬는 중에는 투약 알림을 만들지 않는다
    @Test func noDoseNotificationsWhilePaused() {
        let pause = PauseSnapshot(start: TestCalendar.date(2026, 10, 27))
        let p = prescription(pauses: [pause])
        let doses = [dose(TestCalendar.date(2026, 10, 22, 20), sequence: 1)]
        let now = TestCalendar.date(2026, 10, 28, 9)
        let cycles = CycleRules.cycles(for: p, doses: doses, now: now, until: now.addingTimeInterval(28 * 86_400), calendar: calendar)
        let due = cycles.filter { !$0.isPaused && CycleRules.doses(in: $0, from: doses).isEmpty && $0.scheduledDate > now }
        #expect(due.isEmpty)
    }

    /// 위젯은 "쉬는 중", 다음 예정 없음
    @Test func widgetShowsPaused() {
        let pause = PauseSnapshot(start: TestCalendar.date(2026, 10, 27))
        let p = prescription(pauses: [pause])
        let doses = [dose(TestCalendar.date(2026, 10, 22, 20), sequence: 1)]
        let now = TestCalendar.date(2026, 10, 28, 9)
        let snapshot = WidgetRules.snapshot(prescription: p, doses: doses, allDoses: doses, now: now, calendar: calendar)
        #expect(snapshot.phase == .paused)
        #expect(snapshot.scheduledDate == nil)
        #expect(snapshot.countdown(at: now, calendar: calendar) == .paused)
    }
}
