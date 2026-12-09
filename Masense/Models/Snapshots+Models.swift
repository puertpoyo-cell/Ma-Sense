import Foundation
import SwiftData

// SwiftData 모델 → Rules 스냅샷 변환. Rules는 모델을 모른다.

extension Prescription {
    var snapshot: PrescriptionSnapshot {
        PrescriptionSnapshot(
            startDate: startDate,
            scheduledWeekday: scheduledWeekday,
            scheduledHour: scheduledHour,
            scheduledMinute: scheduledMinute,
            dosesPerPen: dosesPerPen,
            totalDoses: totalDoses,
            nextClinicDate: nextClinicDate,
            endDate: endDate,
            doseLabel: doseLabel,
            // D54: 쉬는 기간은 처방과 관계 없는 모델이라 같은 저장소에서 읽어 붙인다 (모든 화면·알림·위젯이 같은 규칙을 보게)
            pauses: modelContext.map { TreatmentPause.all(in: $0).map(\.snapshot) } ?? []
        )
    }

    var doseSnapshots: [DoseSnapshot] {
        doses.map(\.snapshot)
    }
}

extension Dose {
    var snapshot: DoseSnapshot {
        DoseSnapshot(
            id: id,
            administeredAt: administeredAt,
            scheduledFor: scheduledFor,
            site: site,
            sequence: sequence,
            isCancelled: isCancelled,
            note: note,
            createdAt: createdAt
        )
    }
}

extension ConditionCheck {
    /// `dose`가 없는 체크는 스냅샷을 만들 수 없다
    var snapshot: ConditionCheckSnapshot? {
        guard let dose else { return nil }
        return ConditionCheckSnapshot(
            doseID: dose.id,
            window: window,
            checkedAt: checkedAt,
            symptoms: symptoms,
            appetite: appetite,
            note: note
        )
    }
}

extension UserSettings {
    var snapshot: SettingsSnapshot {
        SettingsSnapshot(
            reminderEnabled: reminderEnabled,
            eveningReminderHour: eveningReminderHour,
            conditionCheckEnabled: conditionCheckEnabled,
            clinicReminderDaysBefore: clinicReminderDaysBefore,
            exhaustionReminderDosesLeft: exhaustionReminderDosesLeft,
            weightReminderEnabled: weightReminderEnabled,
            weightReminderWeekday: weightReminderWeekday,
            weightReminderHour: weightReminderHour,
            weightReminderMinute: weightReminderMinute
        )
    }
}

extension WeightSample {
    var snapshot: WeightSampleSnapshot {
        WeightSampleSnapshot(measuredAt: measuredAt, kilograms: kilograms, source: source, leanBodyMassKg: leanBodyMassKg, bodyFatPercent: bodyFatPercent)
    }
}

extension ProteinEntry {
    var snapshot: ProteinEntrySnapshot {
        ProteinEntrySnapshot(date: date, meal: meal, foods: foods, estimatedGrams: estimatedGrams)
    }
}

extension StrengthSession {
    var snapshot: StrengthSessionSnapshot {
        StrengthSessionSnapshot(startedAt: startedAt, durationMinutes: durationMinutes, kind: kind, intensity: intensity)
    }
}

extension HabitCheck {
    var snapshot: HabitCheckSnapshot {
        HabitCheckSnapshot(date: date, water: water, fiber: fiber, sleep: sleep)
    }
}

extension ClinicQuestion {
    var snapshot: ClinicQuestionSnapshot {
        ClinicQuestionSnapshot(id: id, text: text, askedAt: askedAt, createdAt: createdAt)
    }
}

extension LabResult {
    var snapshot: LabResultSnapshot {
        LabResultSnapshot(id: id, measuredAt: measuredAt, item: item, customName: customName, value: value, unit: unit)
    }
}
