import Foundation

// `Rules/`는 SwiftData 모델을 직접 받지 않고 값 타입 스냅샷만 받는다 (CLAUDE.md 아키텍처).
// 모델 → 스냅샷 변환은 `Models/Snapshots+Models.swift`에 있다.

struct PrescriptionSnapshot: Equatable {
    let startDate: Date
    /// 1(일)~7(토), `Calendar` weekday
    let scheduledWeekday: Int
    let scheduledHour: Int
    let scheduledMinute: Int
    /// 펜당 회차. 회차 표시 "펜 m의 k번째"에 쓴다
    let dosesPerPen: Int
    /// `penCount * dosesPerPen`
    let totalDoses: Int
    let nextClinicDate: Date?
    /// 처방 종료일 (그날까지 유효). 활성 처방은 nil
    let endDate: Date?
    /// 사용자 메모. 처방 전환 표시에만 쓰고 해석하지 않는다
    let doseLabel: String?
    /// 치료 쉬는 기간 (D54, R29). 처방과 관계없이 모든 처방에 같이 적용된다
    let pauses: [PauseSnapshot]

    init(
        startDate: Date,
        scheduledWeekday: Int,
        scheduledHour: Int,
        scheduledMinute: Int = 0,
        dosesPerPen: Int = 4,
        totalDoses: Int,
        nextClinicDate: Date? = nil,
        endDate: Date? = nil,
        doseLabel: String? = nil,
        pauses: [PauseSnapshot] = []
    ) {
        self.startDate = startDate
        self.scheduledWeekday = scheduledWeekday
        self.scheduledHour = scheduledHour
        self.scheduledMinute = scheduledMinute
        self.dosesPerPen = dosesPerPen
        self.totalDoses = totalDoses
        self.nextClinicDate = nextClinicDate
        self.endDate = endDate
        self.doseLabel = doseLabel
        self.pauses = pauses
    }
}

/// 치료 쉬는 기간 한 개 (D54, RULES.md R29). `[start, end)`, `end`가 nil이면 지금도 쉬는 중
struct PauseSnapshot: Equatable {
    let start: Date
    let end: Date?
    /// "치료 마침"으로 시작했는지. 문구만 다르다
    let endsTreatment: Bool

    init(start: Date, end: Date? = nil, endsTreatment: Bool = false) {
        self.start = start
        self.end = end
        self.endsTreatment = endsTreatment
    }

    func covers(_ date: Date) -> Bool {
        date >= start && (end.map { date < $0 } ?? true)
    }
}

struct DoseSnapshot: Equatable, Identifiable {
    let id: UUID
    let administeredAt: Date
    let scheduledFor: Date
    /// nil = 부위 기록 없음 (D6 지난 투약 한꺼번에 입력). 바디맵 이력에서 빠진다
    let site: BodySite?
    let sequence: Int
    let isCancelled: Bool
    /// 자유 메모. 기록 탭 메모 표시, 리포트 G 섹션
    let note: String?
    /// 기록을 만든 시각. 컨디션 창이 닫힌 뒤 늦게 기록한 투약을 가린다 (HistoryModel). 모르면 nil
    let createdAt: Date?

    init(
        id: UUID = UUID(),
        administeredAt: Date,
        scheduledFor: Date,
        site: BodySite?,
        sequence: Int,
        isCancelled: Bool = false,
        note: String? = nil,
        createdAt: Date? = nil
    ) {
        self.id = id
        self.administeredAt = administeredAt
        self.scheduledFor = scheduledFor
        self.site = site
        self.sequence = sequence
        self.isCancelled = isCancelled
        self.note = note
        self.createdAt = createdAt
    }
}

struct ConditionCheckSnapshot: Equatable {
    let doseID: UUID
    let window: ConditionWindow
    let checkedAt: Date
    let symptoms: [SymptomEntry]
    let appetite: AppetiteLevel
    let note: String?

    init(
        doseID: UUID,
        window: ConditionWindow,
        checkedAt: Date,
        symptoms: [SymptomEntry] = [],
        appetite: AppetiteLevel = .normal,
        note: String? = nil
    ) {
        self.doseID = doseID
        self.window = window
        self.checkedAt = checkedAt
        self.symptoms = symptoms
        self.appetite = appetite
        self.note = note
    }
}

struct SettingsSnapshot: Equatable {
    let reminderEnabled: Bool
    let eveningReminderHour: Int
    let conditionCheckEnabled: Bool
    let clinicReminderDaysBefore: Int
    let exhaustionReminderDosesLeft: Int
    /// D7 주 1회 체중 기록 알림. 요일 nil이면 투약 요일
    let weightReminderEnabled: Bool
    let weightReminderWeekday: Int?
    let weightReminderHour: Int
    let weightReminderMinute: Int

    init(
        reminderEnabled: Bool = true,
        eveningReminderHour: Int = 20,
        conditionCheckEnabled: Bool = true,
        clinicReminderDaysBefore: Int = 1,
        exhaustionReminderDosesLeft: Int = 2,
        weightReminderEnabled: Bool = true,
        weightReminderWeekday: Int? = nil,
        weightReminderHour: Int = 8,
        weightReminderMinute: Int = 0
    ) {
        self.reminderEnabled = reminderEnabled
        self.eveningReminderHour = eveningReminderHour
        self.conditionCheckEnabled = conditionCheckEnabled
        self.clinicReminderDaysBefore = clinicReminderDaysBefore
        self.exhaustionReminderDosesLeft = exhaustionReminderDosesLeft
        self.weightReminderEnabled = weightReminderEnabled
        self.weightReminderWeekday = weightReminderWeekday
        self.weightReminderHour = weightReminderHour
        self.weightReminderMinute = weightReminderMinute
    }
}

struct WeightSampleSnapshot: Equatable {
    let measuredAt: Date
    let kilograms: Double
    /// 리포트 D 섹션 출처 표기
    let source: WeightSource
    /// 제지방량 (M2, 리포트 F)
    let leanBodyMassKg: Double?
    /// 체지방률 0~100 (D11)
    let bodyFatPercent: Double?

    init(measuredAt: Date, kilograms: Double, source: WeightSource = .manual, leanBodyMassKg: Double? = nil, bodyFatPercent: Double? = nil) {
        self.measuredAt = measuredAt
        self.kilograms = kilograms
        self.source = source
        self.leanBodyMassKg = leanBodyMassKg
        self.bodyFatPercent = bodyFatPercent
    }
}

// MARK: M2

struct ProteinEntrySnapshot: Equatable {
    let date: Date
    let meal: MealSlot
    let foods: [ProteinFood]
    let estimatedGrams: Int
}

struct StrengthSessionSnapshot: Equatable {
    let startedAt: Date
    let durationMinutes: Int
    let kind: SessionKind
    let intensity: Intensity

    init(startedAt: Date, durationMinutes: Int, kind: SessionKind, intensity: Intensity = .moderate) {
        self.startedAt = startedAt
        self.durationMinutes = durationMinutes
        self.kind = kind
        self.intensity = intensity
    }
}

struct HabitCheckSnapshot: Equatable {
    let date: Date
    let water: Bool
    let fiber: Bool
    let sleep: Bool
}

// MARK: D6

struct ClinicQuestionSnapshot: Equatable, Identifiable {
    let id: UUID
    let text: String
    /// nil이면 아직 묻지 않음
    let askedAt: Date?
    let createdAt: Date

    init(id: UUID = UUID(), text: String, askedAt: Date? = nil, createdAt: Date) {
        self.id = id
        self.text = text
        self.askedAt = askedAt
        self.createdAt = createdAt
    }
}
