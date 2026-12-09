import Foundation

/// S1 오늘 화면에 그릴 내용. 규칙(R2·R5·R7·R13)을 조합할 뿐 새로 판단하지 않는다.
struct TodayModel: Equatable {
    /// 하이브리드 카운트다운 (DESIGN_SYSTEM.md 5.2). 남은 시간 24시간을 기준으로 D-n과 D-Day + 시간·분을 나눈다
    enum Countdown: Equatable {
        /// 처방 없음 (빈 상태)
        case noPrescription
        /// 처방 소진. "새 처방을 입력하세요"
        case exhausted
        /// 24시간 이상 남음. `days`는 달력 날짜 차이 (D-n).
        /// `canLogEarly`는 이미 그 마디 구간 안이라 미리 맞은 기록을 받을 수 있는지 (R1)
        case daysLeft(scheduled: Date, days: Int, canLogEarly: Bool)
        /// 24시간 미만 남음. D-Day + n시간 n분
        case hoursLeft(scheduled: Date, hours: Int, minutes: Int)
        /// 예정 시각이 지났고 기록 없음 (D+n). 예정일 당일이면 `daysPast` 0 (D-Day). 질책 없이 "예정일이 지났습니다"
        case overdue(scheduled: Date, daysPast: Int)
        /// 이번 마디 기록 완료. 다음 마디 예정과 D-n
        case done(next: Date?, nextDays: Int?)
        /// R29 치료 쉬는 중·마침 (D54). 다시 시작 버튼
        case paused(since: Date, endsTreatment: Bool)
    }

    static let hoursLeftThreshold: TimeInterval = 24 * 3_600

    struct ConditionPrompt: Equatable {
        let doseID: UUID
        let window: ConditionWindow
    }

    /// 1-4 오늘의 마디 (M2). 사실만, 점수·연속일 없음
    struct DailyCycle: Equatable {
        let filledMeals: Set<MealSlot>
        let protein: ProteinDayStatus
        let week: StrengthWeek
        /// R10 식욕 저하일: "작게 자주"
        let isLowAppetite: Bool
        /// R11 저컨디션 날: 운동 기록에서 걷기·스트레칭·쉬기를 위로
        let isLowCondition: Bool
        let habit: HabitCheckSnapshot?
        /// N-D1 빠른 기록 줄의 "오늘 했음" 점: 운동·체중을 오늘 기록했는지 (많고 적음 아님)
        var exercisedToday = false
        var weighedToday = false
    }

    /// 1-3 체중 카드 스파크라인 주 수
    static let weightWeeks = 8
    /// 1-5 진료 카드는 진료일 7일 이내에만
    static let clinicCardDays = 7
    /// D21 한눈에 그림에 보이는 최근 부위 수
    static let recentSiteCount = 4

    let countdown: Countdown
    let remainingDoses: Int?
    let totalDoses: Int?
    /// 우측 셀 "회차": 취소 제외 기록 수
    let usedDoses: Int?
    /// 우측 셀 "예정 시간": 지금 마디의 예정 (완료면 다음 마디)
    let scheduleDate: Date?
    let conditionPrompt: ConditionPrompt?
    let latestWeight: WeightSampleSnapshot?
    /// R14. 최근 체중과 설정의 키로 계산한 BMI 숫자. 키가 없으면 nil
    let latestBMI: Double?
    let weightSeries: [WeekPoint]
    /// D11. 최근 8주에 기록이 없어 그래프를 마지막 측정까지로 옮겼을 때 그 시각 ("n. n.까지 기록"). 지금까지면 nil
    let weightSeriesShiftedTo: Date?
    /// D11. 가장 최근 체지방률(%)·제지방량(kg). 숫자만
    let latestBodyFat: MetricReading?
    let latestLeanMass: MetricReading?
    /// 스파크라인 투약일 눈금
    let doseDatesInSeries: [Date]
    let clinicDate: Date?
    /// B5: 카운트다운 카드 예정 시간 칸에 한 줄로. 오늘이나 그 뒤 진료일만 (지난 날짜는 nil)
    let upcomingClinicDate: Date?
    let daily: DailyCycle
    /// R8. 표시는 출처가 정해졌을 때만 (AppConfig.paceGuideSource)
    let paceNotice: PaceNotice?
    /// 맨 위 사실 한 줄 (R17, D8)
    let dailyLine: DailyLine?
    /// 마선생 한마디 팝업의 재료 (R20, D18). 자리마다 `CoachRules.next`로 한 줄을 고른다
    let coachContext: CoachContext
    /// 1-1c 지난 마디 정리 (R16, D8). 끝난 구간 중 가장 최근, 기록이 하나도 없으면 nil
    let weeklySummary: WeeklySummary?
    /// 1-1c 패키지 정리 (R18, D9). 4회를 다 쓴 패키지 기간이 끝난 뒤 7일 동안. 보이면 주간 정리 대신
    let packageSummary: PackageSummary?
    /// D14 한눈에 카드: 가장 최근에 기록한 부위 (모든 처방, 부위 기록 없음 제외)
    let lastSite: SiteUse?
    /// D21 한눈에 그림: 최근 부위 4회, 최근 순. 첫 번째만 또렷하고 뒤로 갈수록 흐리게 (R6, 추천 없음)
    let recentSites: [SiteUse]
    /// 1-1b 펜 현황 (R13-1, D7)과 소진 예상일 (R13)
    let pens: PenStatus?
    let exhaustionDate: Date?
    /// R3-1 (D6). 처방의 첫 기록보다 앞선 누락 마디 수 = 이 앱을 쓰기 전에 맞았을 수 있는 주. 남은 회차가 없으면 0
    let backfillCount: Int

    init(
        prescription: PrescriptionSnapshot?,
        doses: [DoseSnapshot],
        checks: [ConditionCheckSnapshot],
        weights: [WeightSampleSnapshot],
        proteins: [ProteinEntrySnapshot] = [],
        sessions: [StrengthSessionSnapshot] = [],
        habits: [HabitCheckSnapshot] = [],
        proteinTarget: Int? = nil,
        heightCm: Double? = nil,
        allDoses: [DoseSnapshot]? = nil,
        visitDates: [Date] = [],
        openQuestions: Int = 0,
        now: Date,
        calendar: Calendar
    ) {
        // 부위·체중은 처방과 무관하게 본다 (모든 처방의 기록)
        dailyLine = DailyLineRules.line(
            prescription: prescription,
            doses: doses,
            allDoses: allDoses ?? doses,
            weights: weights,
            now: now,
            calendar: calendar
        )
        weeklySummary = prescription
            .flatMap { WeeklySummaryRules.finishedPeriods(prescription: $0, now: now, calendar: calendar, limit: 1).first }
            .map { period in
                WeeklySummaryRules.summary(
                    period: period,
                    doses: allDoses ?? doses,
                    checks: checks,
                    weights: weights,
                    proteins: proteins,
                    sessions: sessions,
                    proteinTarget: proteinTarget,
                    calendar: calendar
                )
            }
            .flatMap { $0.isEmpty ? nil : $0 }
        recentSites = SiteRules.siteHistory(doses: allDoses ?? doses, limit: Self.recentSiteCount)
        lastSite = recentSites.first
        // 처방의 기록만으로 패키지를 센다
        packageSummary = PackageSummaryRules.recentlyFinished(doses: doses, now: now, calendar: calendar).map { package in
            PackageSummaryRules.summary(
                package: package,
                doses: doses,
                checks: checks,
                weights: weights,
                proteins: proteins,
                sessions: sessions,
                proteinTarget: proteinTarget,
                calendar: calendar
            )
        }

        let todayProteins = ProteinRules.entries(on: now, from: proteins, calendar: calendar)
        daily = DailyCycle(
            filledMeals: Set(todayProteins.map(\.meal)),
            protein: ProteinRules.proteinDayStatus(entries: todayProteins, target: proteinTarget),
            week: StrengthRules.strengthWeekSummary(sessions: sessions, weekOf: now, calendar: calendar),
            isLowAppetite: ConditionRules.isLowAppetiteDay(checks: checks, now: now),
            isLowCondition: ConditionRules.isLowConditionDay(checks: checks, now: now),
            habit: habits.first { calendar.isDate($0.date, inSameDayAs: now) },
            exercisedToday: sessions.contains { calendar.isDate($0.startedAt, inSameDayAs: now) },
            weighedToday: weights.contains { calendar.isDate($0.measuredAt, inSameDayAs: now) }
        )
        coachContext = CoachContext(
            dailyLine: dailyLine,
            isLowCondition: daily.isLowCondition,
            isLowAppetite: daily.isLowAppetite,
            proteinEntriesToday: todayProteins.count,
            strengthThisWeek: daily.week.strengthCount,
            clinicNeedsRecord: CoachRules.clinicNeedsRecord(nextClinicDate: prescription?.nextClinicDate, visitDates: visitDates, now: now, calendar: calendar),
            // D44 기록·진료 상황에 맞춘 제안의 근거
            facts: CoachFactsRules.facts(
                prescription: prescription,
                doses: doses,
                checks: checks,
                openQuestions: openQuestions,
                recordDates: (allDoses ?? doses).filter { !$0.isCancelled }.map(\.administeredAt)
                    + checks.map(\.checkedAt) + weights.map(\.measuredAt) + proteins.map(\.date)
                    + sessions.map(\.startedAt) + habits.map(\.date),
                now: now,
                calendar: calendar
            )
        )

        latestWeight = WeightRules.latestSample(weights)
        latestBMI = latestWeight.flatMap { WeightRules.bmi(kilograms: $0.kilograms, heightCm: heightCm) }
        latestBodyFat = WeightRules.latestReading(weights, metric: .bodyFat)
        latestLeanMass = WeightRules.latestReading(weights, metric: .leanMass)
        let seriesEnd = WeightRules.seriesEnd(samples: weights, weeks: Self.weightWeeks, now: now, calendar: calendar)
        let series = WeightRules.weeklyWeightSeries(samples: weights, weeks: Self.weightWeeks, now: seriesEnd, calendar: calendar)
        weightSeries = series
        weightSeriesShiftedTo = seriesEnd < now ? seriesEnd : nil
        // 옮긴 그래프(지난 기록)로는 속도 안내를 하지 않는다
        paceNotice = seriesEnd < now ? nil : PaceRules.paceNotice(series: series)
        doseDatesInSeries = WeightRules.doseTicks(doses: doses, series: series, now: seriesEnd)

        guard let p = prescription else {
            countdown = .noPrescription
            remainingDoses = nil
            totalDoses = nil
            usedDoses = nil
            scheduleDate = nil
            conditionPrompt = nil
            clinicDate = nil
            upcomingClinicDate = nil
            backfillCount = 0
            pens = nil
            exhaustionDate = nil
            return
        }

        let remaining = PrescriptionRules.remainingDoses(p: p, doses: doses)
        remainingDoses = remaining
        totalDoses = p.totalDoses
        pens = PrescriptionRules.penStatus(p: p, doses: doses)
        exhaustionDate = PrescriptionRules.exhaustionEstimate(p: p, doses: doses, now: now, calendar: calendar)
        backfillCount = remaining > 0
            ? BackfillRules.leadingCount(candidates: BackfillRules.candidates(prescription: p, doses: doses, now: now, calendar: calendar), doses: doses)
            : 0
        usedDoses = PrescriptionRules.usedDoses(doses)
        conditionPrompt = ConditionRules.openConditionWindows(doses: doses, checks: checks, now: now)
            .first
            .map { ConditionPrompt(doseID: $0.dose.id, window: $0.window) }
        clinicDate = Self.clinicDateToShow(p.nextClinicDate, now: now, calendar: calendar)
        upcomingClinicDate = p.nextClinicDate.flatMap { Self.daysBetween(now, $0, calendar: calendar) >= 0 ? $0 : nil }

        let cycles = CycleRules.cycles(for: p, doses: doses, now: now, until: .distantFuture, calendar: calendar)
        switch CycleRules.nextDose(cycles: cycles, doses: doses, now: now, pauses: p.pauses) {
        case nil:
            countdown = .exhausted
            scheduleDate = nil
        case let .due(cycle, remaining)?:
            scheduleDate = cycle.scheduledDate
            if remaining >= Self.hoursLeftThreshold {
                let days = max(1, Self.daysBetween(now, cycle.scheduledDate, calendar: calendar))
                countdown = .daysLeft(scheduled: cycle.scheduledDate, days: days, canLogEarly: cycle.contains(now))
            } else {
                let totalMinutes = Int(remaining / 60)
                countdown = .hoursLeft(scheduled: cycle.scheduledDate, hours: totalMinutes / 60, minutes: totalMinutes % 60)
            }
        case let .overdue(cycle, _)?:
            scheduleDate = cycle.scheduledDate
            countdown = .overdue(scheduled: cycle.scheduledDate, daysPast: max(0, Self.daysBetween(cycle.scheduledDate, now, calendar: calendar)))
        case let .paused(pause)?:
            // R29 쉬는 중: 다음 예정을 보이지 않는다
            scheduleDate = nil
            countdown = .paused(since: pause.start, endsTreatment: pause.endsTreatment)
        case let .done(_, next)?:
            scheduleDate = next?.scheduledDate
            countdown = .done(
                next: next?.scheduledDate,
                nextDays: next.map { Self.daysBetween(now, $0.scheduledDate, calendar: calendar) }
            )
        }
    }

    static func clinicDateToShow(_ clinic: Date?, now: Date, calendar: Calendar) -> Date? {
        guard let clinic else { return nil }
        let days = daysBetween(now, clinic, calendar: calendar)
        return (0...clinicCardDays).contains(days) ? clinic : nil
    }

    /// 달력 날짜 기준 일수 차이 (시각 무시)
    static func daysBetween(_ from: Date, _ to: Date, calendar: Calendar) -> Int {
        calendar.dateComponents([.day], from: calendar.startOfDay(for: from), to: calendar.startOfDay(for: to)).day ?? 0
    }
}
