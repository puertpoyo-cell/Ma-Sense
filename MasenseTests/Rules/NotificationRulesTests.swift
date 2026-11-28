import Foundation
import Testing

@testable import Masense

// RULES.md R4
struct NotificationRulesTests {
    private let calendar = TestCalendar.seoul
    private let now = TestCalendar.date(2026, 10, 16, 9)

    /// 목요일, 12회차, 다음 진료 11-10
    private func prescription(hour: Int = 20, totalDoses: Int = 12, clinic: Date? = TestCalendar.date(2026, 11, 10, 10)) -> PrescriptionSnapshot {
        PrescriptionSnapshot(startDate: TestCalendar.date(2026, 10, 16, 9), scheduledWeekday: 5, scheduledHour: hour, totalDoses: totalDoses, nextClinicDate: clinic)
    }

    private func dose(_ month: Int, _ day: Int, hour: Int = 20) -> DoseSnapshot {
        let date = TestCalendar.date(2026, month, day, hour)
        return DoseSnapshot(administeredAt: date, scheduledFor: date, site: .abdomenUpperLeft, sequence: 1)
    }

    private func makePlan(
        p: PrescriptionSnapshot? = nil,
        settings: SettingsSnapshot = SettingsSnapshot(),
        doses: [DoseSnapshot] = [],
        checks: [ConditionCheckSnapshot] = [],
        now: Date? = nil
    ) -> [PlannedNotification] {
        NotificationRules.notificationPlan(p: p ?? prescription(), settings: settings, doses: doses, checks: checks, now: now ?? self.now, calendar: calendar)
    }

    @Test func fourWeekHorizonAndSortedUniqueIDs() {
        let plan = makePlan()
        let due = plan.filter { $0.kind == .doseDue }
        // 10-22, 10-29, 11-05, 11-12 까지. 11-19는 4주 밖
        #expect(due.map(\.fireDate) == [
            TestCalendar.date(2026, 10, 22, 20),
            TestCalendar.date(2026, 10, 29, 20),
            TestCalendar.date(2026, 11, 5, 20),
            TestCalendar.date(2026, 11, 12, 20),
        ])
        #expect(plan.filter { $0.kind == .doseEvening }.isEmpty) // 예정 20:00 = 저녁 20:00 → 리마인드 없음
        #expect(plan.filter { $0.kind == .clinicSoon }.map(\.fireDate) == [TestCalendar.date(2026, 11, 9, 9)])
        #expect(plan.filter { $0.kind == .prescriptionLow }.isEmpty)
        #expect(Set(plan.map(\.id)).count == plan.count)
        #expect(plan.map(\.fireDate) == plan.map(\.fireDate).sorted())
    }

    @Test func eveningReminderOnlyWhenScheduledBeforeEveningHour() {
        let plan = makePlan(p: prescription(hour: 9))
        let evenings = plan.filter { $0.kind == .doseEvening }
        #expect(evenings.count == 4)
        #expect(evenings.first?.fireDate == TestCalendar.date(2026, 10, 22, 20))
    }

    @Test func loggedDoseRemovesCycleRemindersAndAddsConditionChecks() {
        let logged = dose(10, 22)
        let now = TestCalendar.date(2026, 10, 22, 21)
        let plan = makePlan(p: prescription(hour: 9), doses: [logged], now: now)

        #expect(!plan.contains { $0.id == "dose.due.0" })
        #expect(!plan.contains { $0.id == "dose.evening.0" })
        #expect(plan.contains { $0.id == "dose.due.1" })
        #expect(plan.filter { $0.kind == .conditionH24 }.map(\.fireDate) == [TestCalendar.date(2026, 10, 23, 20)])
        #expect(plan.filter { $0.kind == .conditionH48 }.map(\.fireDate) == [TestCalendar.date(2026, 10, 24, 20)])
    }

    @Test func answeredConditionWindowIsNotScheduled() {
        let logged = dose(10, 22)
        let h24 = ConditionCheckSnapshot(doseID: logged.id, window: .h24, checkedAt: TestCalendar.date(2026, 10, 23, 12))
        let plan = makePlan(doses: [logged], checks: [h24], now: TestCalendar.date(2026, 10, 23, 13))
        #expect(plan.filter { $0.kind == .conditionH24 }.isEmpty)
        #expect(plan.filter { $0.kind == .conditionH48 }.count == 1)
    }

    @Test func lowPrescriptionNoticeRidesWithNextDoseOnce() {
        let plan = makePlan(p: prescription(totalDoses: 2))
        let low = plan.filter { $0.kind == .prescriptionLow }
        #expect(low.count == 1)
        #expect(low.first?.fireDate == TestCalendar.date(2026, 10, 22, 20))
        #expect(low.first?.argument == 2)
    }

    @Test func settingsToggles() {
        let noReminder = makePlan(settings: SettingsSnapshot(reminderEnabled: false), doses: [dose(10, 22)], now: TestCalendar.date(2026, 10, 22, 21))
        #expect(noReminder.allSatisfy { $0.kind == .conditionH24 || $0.kind == .conditionH48 || $0.kind == .clinicSoon })

        let noCondition = makePlan(settings: SettingsSnapshot(conditionCheckEnabled: false), doses: [dose(10, 22)], now: TestCalendar.date(2026, 10, 22, 21))
        #expect(!noCondition.contains { $0.kind == .conditionH24 || $0.kind == .conditionH48 })

        let noClinic = makePlan(p: prescription(clinic: nil))
        #expect(!noClinic.contains { $0.kind == .clinicSoon })
    }

    @Test func pastFireDatesAreSkipped() {
        let plan = makePlan(now: TestCalendar.date(2026, 10, 22, 20, 1))
        #expect(!plan.contains { $0.id == "dose.due.0" })
        #expect(plan.contains { $0.id == "dose.due.1" })
    }

    // MARK: R4-2 체중 기록 알림 (D7)

    @Test func weightReminderFollowsDoseWeekdayAtEightByDefault() {
        // 지금 10-16(금) 09:00, 투약 요일 목요일 → 10-22, 10-29, 11-05, 11-12 08:00
        let plan = NotificationRules.weightReminders(settings: SettingsSnapshot(), prescriptionWeekday: 5, weights: [], now: now, calendar: calendar)
        #expect(plan.map(\.fireDate) == [
            TestCalendar.date(2026, 10, 22, 8),
            TestCalendar.date(2026, 10, 29, 8),
            TestCalendar.date(2026, 11, 5, 8),
            TestCalendar.date(2026, 11, 12, 8),
        ])
        #expect(plan.allSatisfy { $0.kind == .weightDue })
        #expect(Set(plan.map(\.id)).count == 4)
        #expect(plan.first?.id == "weight.due.20261022")
    }

    @Test func weightReminderUsesChosenDayAndSkipsTodayWhenRecorded() {
        // 금요일 21:30으로 정하면 오늘(10-16 금) 저녁부터
        let settings = SettingsSnapshot(weightReminderWeekday: 6, weightReminderHour: 21, weightReminderMinute: 30)
        let plan = NotificationRules.weightReminders(settings: settings, prescriptionWeekday: 5, weights: [], now: now, calendar: calendar)
        #expect(plan.first?.fireDate == TestCalendar.date(2026, 10, 16, 21, 30))
        #expect(plan.count == 4)

        // 오늘 이미 재었으면 오늘 알림은 없다
        let measured = WeightSampleSnapshot(measuredAt: TestCalendar.date(2026, 10, 16, 7), kilograms: 80)
        let afterRecord = NotificationRules.weightReminders(settings: settings, prescriptionWeekday: 5, weights: [measured], now: now, calendar: calendar)
        #expect(afterRecord.first?.fireDate == TestCalendar.date(2026, 10, 23, 21, 30))

        // 끄면 없음. 처방도 요일도 없으면 월요일
        #expect(NotificationRules.weightReminders(settings: SettingsSnapshot(weightReminderEnabled: false), prescriptionWeekday: 5, weights: [], now: now, calendar: calendar).isEmpty)
        let monday = NotificationRules.weightReminders(settings: SettingsSnapshot(), prescriptionWeekday: nil, weights: [], now: now, calendar: calendar)
        #expect(monday.first?.fireDate == TestCalendar.date(2026, 10, 19, 8))
    }

    // D28 당일 진료 알림: 예약 시각이 있으면 2시간 전, 날짜만이면 오전 9시
    @Test func sameDayClinicReminderUsesAppointmentTime() {
        let sameDay = SettingsSnapshot(clinicReminderDaysBefore: 0)
        let timed = makePlan(p: prescription(clinic: TestCalendar.date(2026, 11, 10, 14, 30)), settings: sameDay)
        #expect(timed.filter { $0.kind == .clinicSoon }.map(\.fireDate) == [TestCalendar.date(2026, 11, 10, 12, 30)])
        let dateOnly = makePlan(p: prescription(clinic: TestCalendar.date(2026, 11, 10)), settings: sameDay)
        #expect(dateOnly.filter { $0.kind == .clinicSoon }.map(\.fireDate) == [TestCalendar.date(2026, 11, 10, 9)])
    }
}

// D47 마선생 알림: 할 일이 생긴 날에만, 하루 하나
struct CoachReminderTests {
    private let calendar = TestCalendar.seoul
    private func d(_ m: Int, _ day: Int, _ h: Int = 0, _ min: Int = 0) -> Date { TestCalendar.date(2026, m, day, h, min) }

    private func plan(enabled: Bool = true, clinic: Date? = nil, questions: Int = 0, pens: Date? = nil, last: Date? = nil, now: Date) -> [PlannedNotification] {
        NotificationRules.coachReminders(enabled: enabled, nextClinicDate: clinic, openQuestions: questions, pensLastDose: pens,
                                         lastRecord: last, now: now, calendar: calendar)
    }

    // D53 한 주 정리: 구간 마지막 날 저녁, 다른 마선생 알림이 있는 날은 양보
    @Test func weeklyNoteYieldsToOtherCoachReminders() {
        let weekly = (fire: d(11, 19, 20), text: "note")
        let alone = NotificationRules.coachReminders(enabled: true, nextClinicDate: nil, openQuestions: 0, pensLastDose: nil, lastRecord: nil,
                                                     weekly: weekly, now: d(11, 16, 9), calendar: calendar)
        #expect(alone == [PlannedNotification(id: "coach.weekly", kind: .coachWeekly, fireDate: d(11, 19, 20), text: "note")])
        let withClinic = NotificationRules.coachReminders(enabled: true, nextClinicDate: d(11, 20, 10), openQuestions: 0, pensLastDose: nil, lastRecord: nil,
                                                          weekly: weekly, now: d(11, 16, 9), calendar: calendar)
        #expect(withClinic.map(\.kind) == [.coachClinicEve])
        #expect(NotificationKind.coachWeekly.isCoach)
    }

    @Test func weeklyNotePartsSkipZerosAndFireOnLastEvening() {
        let period = DateInterval(start: d(11, 13), end: d(11, 20))
        let summary = WeeklySummary(period: period, doseCount: 1, conditionCheckCount: 2, topSymptoms: [], weightCount: 0, weightChangeText: nil,
                                    proteinDays: 5, proteinMetDays: nil, strengthCount: 0, lightActivityCount: 3)
        #expect(WeeklySummaryRules.noteParts(summary) == [.doses(1), .conditionChecks(2), .proteinDays(5), .lightActivity(3)])
        #expect(WeeklySummaryRules.noteFireDate(period: period, calendar: calendar) == d(11, 19, 20))
    }

    @Test func clinicEveOnlyWhenQuestionsEmpty() {
        let p = plan(clinic: d(11, 20, 10), now: d(11, 10, 9))
        #expect(p == [PlannedNotification(id: "coach.clinicEve", kind: .coachClinicEve, fireDate: d(11, 19, 20))])
        #expect(plan(clinic: d(11, 20, 10), questions: 1, now: d(11, 10, 9)).isEmpty)
        #expect(plan(enabled: false, clinic: d(11, 20, 10), now: d(11, 10, 9)).isEmpty)
    }

    @Test func pensShortOnLastDoseDayNoon() {
        let p = plan(pens: d(11, 22, 20), now: d(11, 10, 9))
        #expect(p.map(\.id) == ["coach.pensShort"])
        #expect(p.first?.fireDate == d(11, 22, 12, 30))
    }

    @Test func recordGapThreeDaysThenWeekly() {
        let p = plan(last: d(11, 10, 8), now: d(11, 10, 9))
        #expect(p.map(\.fireDate) == [d(11, 13, 20), d(11, 20, 20), d(11, 27, 20), d(12, 4, 20)])
        #expect(p.first?.argument == 3)
        #expect(p.dropFirst().first?.argument == 10)
        // 이미 3일이 지났으면 다음 주기부터
        #expect(plan(last: d(11, 1, 8), now: d(11, 10, 9)).first?.fireDate == d(11, 11, 20))
    }

    @Test func oneADayByPriority() {
        // 11/13 저녁에 진료 전날·기록 빔이 겹치면 진료만
        let p = plan(clinic: d(11, 14, 10), last: d(11, 10, 8), now: d(11, 10, 9))
        #expect(p.filter { calendar.isDate($0.fireDate, inSameDayAs: d(11, 13)) }.map(\.kind) == [.coachClinicEve])
        #expect(NotificationKind.coachRecordGap.isCoach && !NotificationKind.doseDue.isCoach)
    }
}
