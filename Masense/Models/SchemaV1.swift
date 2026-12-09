import Foundation
import SwiftData

/// 출시 스키마 1.0.0 (DATA_MODEL.md "스키마 버전"). 2026-10-22 출시 전 재정리: CloudKit 호환 규칙(B)과 처방 endDate(C)를 담아
/// 이전 개발용 V1~V3 이력을 접었다. 스키마를 바꿀 때는 바뀌는 모델의 고정 사본을 이 버전에 두고
/// 다음 버전과 `MasenseMigrationPlan`의 단계를 더한다. CloudKit 규칙 5에 따라 변경은 필드·모델 추가만.
/// V2(D5)에서 `UserSettings.heightCm`이 더해져 `UserSettings`만 고정 사본을 둔다.
/// V3(D6)는 `ClinicQuestion` 모델만 더해 기존 모델은 V2와 같다 (고정 사본 없음).
/// V4(D7)에서 `UserSettings`에 체중 알림 필드가 더해져 V2·V3는 `SchemaV2.UserSettings` 고정 사본을 쓴다.
/// V5(D11)에서 `WeightSample`에 체지방률이 더해져 V1~V4는 `SchemaV1.WeightSample` 고정 사본을 쓴다.
/// V7(N-E3)에서 `HabitCheck`에 그날 메모가 더해져 V1~V6는 `SchemaV1.HabitCheck` 고정 사본을 쓴다.
enum SchemaV1: VersionedSchema {
    static let versionIdentifier = Schema.Version(1, 0, 0)

    static var models: [any PersistentModel.Type] {
        [
            SchemaV1.Prescription.self,
            SchemaV1.Dose.self,
            SchemaV1.ConditionCheck.self,
            SchemaV1.WeightSample.self,
            SchemaV1.UserSettings.self,
            ProteinEntry.self,
            StrengthSession.self,
            SchemaV1.HabitCheck.self,
        ]
    }

    /// 1.0.0의 `UserSettings` 고정 사본 (V1 저장소를 열고 V2로 옮길 때만 쓴다)
    @Model
    final class UserSettings {
        var id: UUID = UUID()
        var hasAcceptedRoleNotice: Bool = false
        var hasConfirmedAdult: Bool = false
        var reminderEnabled: Bool = true
        var eveningReminderHour: Int = 20
        var conditionCheckEnabled: Bool = true
        var clinicReminderDaysBefore: Int = 1
        var exhaustionReminderDosesLeft: Int = 2
        var proteinTargetGrams: Int?
        var bodyWeightForGuideKg: Double?
        var healthKitAuthorized: Bool = false
        var hasPurchasedPro: Bool = false
        var reportTheme: String = "midnight"
        var reportDefaultPeriod: String?
        var createdAt: Date = Date.now

        init() {}
    }

    /// 1.0.0~1.7.0의 `Prescription`·`Dose`·`ConditionCheck` 고정 사본 (관계가 옵셔널 아님). V1~V8 저장소를 열고 V9로 옮길 때만 쓴다 (D34)
    @Model
    final class Prescription {
        var id: UUID = UUID()
        var startDate: Date = Date.now
        var penCount: Int = 1
        var dosesPerPen: Int = 4
        var intervalDays: Int = 7
        var scheduledWeekday: Int = 5
        var scheduledHour: Int = 20
        var scheduledMinute: Int = 0
        var endDate: Date?
        var nextClinicDate: Date?
        var doseLabel: String?
        var isActive: Bool = true
        @Relationship(deleteRule: .cascade, inverse: \SchemaV1.Dose.prescription)
        var doses: [SchemaV1.Dose] = []
        var createdAt: Date = Date.now

        init() {}
    }

    @Model
    final class Dose {
        var id: UUID = UUID()
        var administeredAt: Date = Date.now
        var scheduledFor: Date = Date.now
        var siteRaw: String = "abdomenUpperLeft"
        var sequence: Int = 1
        var note: String?
        var isCancelled: Bool = false
        var prescription: SchemaV1.Prescription?
        @Relationship(deleteRule: .cascade, inverse: \SchemaV1.ConditionCheck.dose)
        var conditionChecks: [SchemaV1.ConditionCheck] = []
        var createdAt: Date = Date.now

        init() {}
    }

    @Model
    final class ConditionCheck {
        var id: UUID = UUID()
        var checkedAt: Date = Date.now
        var windowRaw: String = "h24"
        var symptoms: [SymptomEntry] = []
        var appetiteRaw: String = "normal"
        var note: String?
        var dose: SchemaV1.Dose?
        var createdAt: Date = Date.now

        init() {}
    }

    /// 1.0.0~1.5.0의 `HabitCheck` 고정 사본 (그날 메모 없음). V1~V6 저장소를 열고 V7로 옮길 때만 쓴다
    @Model
    final class HabitCheck {
        var id: UUID = UUID()
        var date: Date = Date.now
        var water: Bool = false
        var fiber: Bool = false
        var sleep: Bool = false
        var createdAt: Date = Date.now

        init() {}
    }

    /// 1.0.0~1.3.0의 `WeightSample` 고정 사본 (체지방률 없음). V1~V4 저장소를 열고 V5로 옮길 때만 쓴다
    @Model
    final class WeightSample {
        var id: UUID = UUID()
        var measuredAt: Date = Date.now
        var kilograms: Double = 0
        var sourceRaw: String = "manual"
        var healthKitUUID: UUID?
        var leanBodyMassKg: Double?
        var createdAt: Date = Date.now

        init() {}
    }
}

/// D5 (2026-10-22 사람 결정): `UserSettings.heightCm` 추가. 옵셔널 필드 추가라 경량 이전
enum SchemaV2: VersionedSchema {
    static let versionIdentifier = Schema.Version(1, 1, 0)

    static var models: [any PersistentModel.Type] {
        [
            SchemaV1.Prescription.self,
            SchemaV1.Dose.self,
            SchemaV1.ConditionCheck.self,
            SchemaV1.WeightSample.self,
            SchemaV2.UserSettings.self,
            ProteinEntry.self,
            StrengthSession.self,
            SchemaV1.HabitCheck.self,
        ]
    }

    /// 1.1.0·1.2.0의 `UserSettings` 고정 사본 (heightCm까지, 체중 알림 필드 없음). V2·V3 저장소를 열고 V4로 옮길 때만 쓴다
    @Model
    final class UserSettings {
        var id: UUID = UUID()
        var hasAcceptedRoleNotice: Bool = false
        var hasConfirmedAdult: Bool = false
        var reminderEnabled: Bool = true
        var eveningReminderHour: Int = 20
        var conditionCheckEnabled: Bool = true
        var clinicReminderDaysBefore: Int = 1
        var exhaustionReminderDosesLeft: Int = 2
        var proteinTargetGrams: Int?
        var bodyWeightForGuideKg: Double?
        var heightCm: Double?
        var healthKitAuthorized: Bool = false
        var hasPurchasedPro: Bool = false
        var reportTheme: String = "midnight"
        var reportDefaultPeriod: String?
        var createdAt: Date = Date.now

        init() {}
    }
}

/// D6 (2026-10-23 사람 결정): 진료 때 물어볼 것 `ClinicQuestion` 모델 추가. 관계 없는 모델 추가라 경량 이전
enum SchemaV3: VersionedSchema {
    static let versionIdentifier = Schema.Version(1, 2, 0)

    static var models: [any PersistentModel.Type] {
        SchemaV2.models + [ClinicQuestion.self]
    }
}

/// D7 (2026-10-23 사람 결정): `UserSettings`에 주 1회 체중 기록 알림 필드 추가. 기본값 있는 필드 추가라 경량 이전
enum SchemaV4: VersionedSchema {
    static let versionIdentifier = Schema.Version(1, 3, 0)

    static var models: [any PersistentModel.Type] {
        [
            SchemaV1.Prescription.self,
            SchemaV1.Dose.self,
            SchemaV1.ConditionCheck.self,
            SchemaV1.WeightSample.self,
            UserSettings.self,
            ProteinEntry.self,
            StrengthSession.self,
            SchemaV1.HabitCheck.self,
            ClinicQuestion.self,
        ]
    }
}

/// D11 (2026-10-25 사람 결정): `WeightSample.bodyFatPercent` 추가 (Apple Health 체지방률). 옵셔널 필드 추가라 경량 이전
enum SchemaV5: VersionedSchema {
    static let versionIdentifier = Schema.Version(1, 4, 0)

    static var models: [any PersistentModel.Type] {
        [
            SchemaV1.Prescription.self,
            SchemaV1.Dose.self,
            SchemaV1.ConditionCheck.self,
            WeightSample.self,
            UserSettings.self,
            ProteinEntry.self,
            StrengthSession.self,
            SchemaV1.HabitCheck.self,
            ClinicQuestion.self,
        ]
    }
}

/// D20 (2026-10-27 사람 결정): 진료 기록 `ClinicVisit`, 검사 결과 `LabResult`, 검사지 사진 `ClinicPhoto` 모델 추가.
/// 기존 모델과 관계가 없는 새 모델끼리의 관계라 경량 이전
enum SchemaV6: VersionedSchema {
    static let versionIdentifier = Schema.Version(1, 5, 0)

    static var models: [any PersistentModel.Type] {
        SchemaV5.models + [ClinicVisit.self, LabResult.self, ClinicPhoto.self]
    }
}

/// N-E3 (2026-10-29 사람 승인): `HabitCheck.note` 그날 메모 추가. 옵셔널 필드 추가라 경량 이전
enum SchemaV7: VersionedSchema {
    static let versionIdentifier = Schema.Version(1, 6, 0)

    static var models: [any PersistentModel.Type] {
        [
            SchemaV1.Prescription.self,
            SchemaV1.Dose.self,
            SchemaV1.ConditionCheck.self,
            WeightSample.self,
            UserSettings.self,
            ProteinEntry.self,
            StrengthSession.self,
            HabitCheck.self,
            ClinicQuestion.self,
            ClinicVisit.self,
            LabResult.self,
            ClinicPhoto.self,
        ]
    }
}

/// D28 (2026-11-01 사람 요청 "진료 결과에 받은 펜·처방 메모"): 받은 펜 기록 `PenSupply` 모델 추가.
/// 기존 모델과 관계 없는 새 모델이라 경량 이전, CloudKit 운영 스키마에도 추가만 (TESTFLIGHT.md 7 다시 배포)
enum SchemaV8: VersionedSchema {
    static let versionIdentifier = Schema.Version(1, 7, 0)

    static var models: [any PersistentModel.Type] {
        SchemaV7.models + [PenSupply.self]
    }
}

/// D34 (2026-11-01, 빌드 33 실기기 CloudKit 오류 134060 "관계가 모두 옵셔널이어야 함: Dose.conditionChecks, Prescription.doses"):
/// 두 관계를 옵셔널로. 저장 이름은 그대로(originalName)라 경량 이전. V1~V8은 `SchemaV1`의 고정 사본을 쓴다
enum SchemaV9: VersionedSchema {
    static let versionIdentifier = Schema.Version(1, 8, 0)

    static var models: [any PersistentModel.Type] {
        [
            Prescription.self,
            Dose.self,
            ConditionCheck.self,
            WeightSample.self,
            UserSettings.self,
            ProteinEntry.self,
            StrengthSession.self,
            HabitCheck.self,
            ClinicQuestion.self,
            ClinicVisit.self,
            LabResult.self,
            ClinicPhoto.self,
            PenSupply.self,
        ]
    }
}

/// D54 (2026-12-09 사람 결정 "쉬는 중 모드 1.0에 넣기"): 관계 없는 `TreatmentPause` 모델 추가 → 경량 이전.
/// 기존 모델은 바뀌지 않아 고정 사본이 없다 (V3·V6과 같은 방식)
enum SchemaV10: VersionedSchema {
    static let versionIdentifier = Schema.Version(1, 9, 0)

    static var models: [any PersistentModel.Type] {
        SchemaV9.models + [TreatmentPause.self]
    }
}

/// 지금 앱이 여는 스키마
typealias CurrentSchema = SchemaV10

enum MasenseMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] {
        [SchemaV1.self, SchemaV2.self, SchemaV3.self, SchemaV4.self, SchemaV5.self, SchemaV6.self, SchemaV7.self, SchemaV8.self, SchemaV9.self, SchemaV10.self]
    }

    static var stages: [MigrationStage] {
        [
            .lightweight(fromVersion: SchemaV1.self, toVersion: SchemaV2.self),
            .lightweight(fromVersion: SchemaV2.self, toVersion: SchemaV3.self),
            .lightweight(fromVersion: SchemaV3.self, toVersion: SchemaV4.self),
            .lightweight(fromVersion: SchemaV4.self, toVersion: SchemaV5.self),
            .lightweight(fromVersion: SchemaV5.self, toVersion: SchemaV6.self),
            .lightweight(fromVersion: SchemaV6.self, toVersion: SchemaV7.self),
            .lightweight(fromVersion: SchemaV7.self, toVersion: SchemaV8.self),
            .lightweight(fromVersion: SchemaV8.self, toVersion: SchemaV9.self),
            .lightweight(fromVersion: SchemaV9.self, toVersion: SchemaV10.self),
        ]
    }
}
