import Foundation
import SwiftData
import Testing

@testable import Masense

// DATA_MODEL.md CloudKit 호환 규칙과 디스크 저장. 출시 스키마 V1(1.0.0) → V2(1.1.0, 키 추가) 경량 이전
@MainActor
struct SchemaTests {
    private func diskStore() throws -> (URL, URL) {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent("schema-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        return (directory, directory.appendingPathComponent("Masense.store"))
    }

    /// 규칙 1: `@Attribute(.unique)` 금지
    @Test func noUniqueAttributes() throws {
        let container = try ModelContainer.masense(inMemory: true)
        for entity in container.schema.entities {
            for attribute in entity.attributes {
                #expect(!attribute.isUnique, "\(entity.name).\(attribute.name)")
            }
        }
    }

    /// 규칙 4: 열거형은 rawValue 문자열로 저장하고, 디스크에 썼다가 다시 열어도 같은 값으로 읽힌다
    @Test func enumsRoundTripAsRawValuesOnDisk() throws {
        let (directory, url) = try diskStore()
        defer { try? FileManager.default.removeItem(at: directory) }
        let checkedAt = TestCalendar.date(2026, 10, 23, 20)

        do {
            let container = try ModelContainer.masense(url: url)
            let context = container.mainContext
            let prescription = Prescription(startDate: TestCalendar.date(2026, 10, 16, 9), penCount: 2, scheduledWeekday: 5, scheduledHour: 20)
            context.insert(prescription)
            let dose = Dose(administeredAt: checkedAt, scheduledFor: checkedAt, site: .thighLeft, sequence: 1)
            context.insert(dose)
            dose.prescription = prescription
            let check = ConditionCheck(checkedAt: checkedAt, window: .h48, symptoms: [SymptomEntry(symptom: .nausea, severity: 2)], appetite: .reduced)
            context.insert(check)
            check.dose = dose
            context.insert(WeightSample(measuredAt: checkedAt, kilograms: 81.5, source: .healthKit))
            context.insert(ProteinEntry(date: TestCalendar.date(2026, 10, 23), meal: .dinner, foods: [.tofu, .egg], estimatedGrams: 16))
            context.insert(StrengthSession(startedAt: checkedAt, durationMinutes: 20, kind: .walk, intensity: .light, source: .healthKit))
            try context.save()
        }

        // 컨테이너를 붙잡아 둔다. 임시값의 mainContext만 쓰면 컨테이너가 해제되어 테스트 프로세스가 죽는다
        let container = try ModelContainer.masense(url: url)
        let context = container.mainContext
        let dose = try #require(try context.fetch(FetchDescriptor<Dose>()).first)
        #expect(dose.site == .thighLeft)
        #expect(dose.siteRaw == "thighLeft")
        #expect(dose.prescription?.doses.count == 1)
        let check = try #require(try context.fetch(FetchDescriptor<ConditionCheck>()).first)
        #expect(check.window == .h48)
        #expect(check.appetite == .reduced)
        #expect(check.symptoms == [SymptomEntry(symptom: .nausea, severity: 2)])
        #expect(try context.fetch(FetchDescriptor<WeightSample>()).first?.source == .healthKit)
        let protein = try #require(try context.fetch(FetchDescriptor<ProteinEntry>()).first)
        #expect(protein.meal == .dinner)
        #expect(protein.foods == [.tofu, .egg])
        let session = try #require(try context.fetch(FetchDescriptor<StrengthSession>()).first)
        #expect(session.kind == .walk)
        #expect(session.intensity == .light)
        #expect(session.source == .healthKit)
    }

    /// 모르는 rawValue(나중 버전이 더한 값 등)는 기본값으로 읽는다. 부위는 "부위 기록 없음"(nil)으로 읽는다 (D6)
    @Test func unknownRawValuesFallBack() {
        let dose = Dose(administeredAt: .now, scheduledFor: .now, site: .thighRight, sequence: 1)
        dose.siteRaw = "unknownSite"
        #expect(dose.site == nil)
        let unknown = Dose(administeredAt: .now, scheduledFor: .now, site: nil, sequence: 1)
        #expect(unknown.siteRaw == Dose.unknownSiteRaw)
        unknown.site = .thighLeft
        #expect(unknown.siteRaw == "thighLeft")
        let protein = ProteinEntry(date: .now, meal: .lunch, foods: [.egg], estimatedGrams: 6)
        protein.foodsRaw = ["egg", "somethingNew"]
        #expect(protein.foods == [.egg, .other])
    }

    /// V1 저장소를 지금 스키마로 열면 기록과 설정이 그대로 남고 키는 비어 있다 (D5, V1 → V2 → V3)
    @Test func schemaV1StoreMigratesToV2() throws {
        let (directory, url) = try diskStore()
        defer { try? FileManager.default.removeItem(at: directory) }

        try autoreleasepool {
            let schema = Schema(versionedSchema: SchemaV1.self)
            let v1 = try ModelContainer(
                for: schema,
                configurations: [ModelConfiguration(schema: schema, url: url, cloudKitDatabase: .none)]
            )
            let context = v1.mainContext
            let settings = SchemaV1.UserSettings()
            settings.hasAcceptedRoleNotice = true
            settings.proteinTargetGrams = 100
            context.insert(settings)
            // D34: V1~V8은 처방·투약·컨디션 고정 사본
            let prescription = SchemaV1.Prescription()
            prescription.startDate = TestCalendar.date(2026, 10, 16, 9)
            prescription.penCount = 2
            context.insert(prescription)
            try context.save()
        }

        let container = try ModelContainer.masense(url: copyStore(url, in: directory))
        let context = container.mainContext
        let settings = try #require(try context.fetch(FetchDescriptor<UserSettings>()).first)
        #expect(settings.hasAcceptedRoleNotice)
        #expect(settings.proteinTargetGrams == 100)
        #expect(settings.heightCm == nil)
        #expect(try context.fetch(FetchDescriptor<Prescription>()).first?.penCount == 2)

        settings.heightCm = 170.5
        try context.save()
        #expect(try context.fetch(FetchDescriptor<UserSettings>()).first?.heightCm == 170.5)
    }

    /// V2 저장소를 지금 스키마로 열면 기록이 그대로 남고 물어볼 것을 새로 적을 수 있다 (D6, V2 → V3)
    @Test func schemaV2StoreMigratesToV3() throws {
        let (directory, url) = try diskStore()
        defer { try? FileManager.default.removeItem(at: directory) }

        try autoreleasepool {
            let schema = Schema(versionedSchema: SchemaV2.self)
            let v2 = try ModelContainer(
                for: schema,
                configurations: [ModelConfiguration(schema: schema, url: url, cloudKitDatabase: .none)]
            )
            let context = v2.mainContext
            let settings = SchemaV2.UserSettings()
            settings.heightCm = 168
            context.insert(settings)
            let prescription = SchemaV1.Prescription()
            prescription.startDate = TestCalendar.date(2026, 10, 16, 9)
            prescription.penCount = 1
            context.insert(prescription)
            let dose = SchemaV1.Dose()
            dose.administeredAt = TestCalendar.date(2026, 10, 22, 20)
            dose.scheduledFor = TestCalendar.date(2026, 10, 22, 20)
            dose.siteRaw = Dose.unknownSiteRaw
            context.insert(dose)
            dose.prescription = prescription
            try context.save()
        }

        let container = try ModelContainer.masense(url: copyStore(url, in: directory))
        let context = container.mainContext
        #expect(try context.fetch(FetchDescriptor<UserSettings>()).first?.heightCm == 168)
        let dose = try #require(try context.fetch(FetchDescriptor<Dose>()).first)
        #expect(dose.site == nil)
        #expect(dose.prescription?.penCount == 1)
        #expect(try context.fetch(FetchDescriptor<ClinicQuestion>()).isEmpty)

        context.insert(ClinicQuestion(text: "질문"))
        try context.save()
        #expect(try context.fetch(FetchDescriptor<ClinicQuestion>()).map(\.text) == ["질문"])
    }

    /// V3 저장소를 지금 스키마로 열면 키·물어볼 것이 남고 체중 알림은 기본값(켜짐, 투약 요일, 8:00)이다 (D7, V3 → V4)
    @Test func schemaV3StoreMigratesToV4() throws {
        let (directory, url) = try diskStore()
        defer { try? FileManager.default.removeItem(at: directory) }

        try autoreleasepool {
            let schema = Schema(versionedSchema: SchemaV3.self)
            let v3 = try ModelContainer(
                for: schema,
                configurations: [ModelConfiguration(schema: schema, url: url, cloudKitDatabase: .none)]
            )
            let context = v3.mainContext
            let settings = SchemaV2.UserSettings()
            settings.heightCm = 171
            settings.reminderEnabled = false
            context.insert(settings)
            context.insert(ClinicQuestion(text: "질문"))
            try context.save()
        }

        let container = try ModelContainer.masense(url: copyStore(url, in: directory))
        let context = container.mainContext
        let settings = try #require(try context.fetch(FetchDescriptor<UserSettings>()).first)
        #expect(settings.heightCm == 171)
        #expect(settings.reminderEnabled == false)
        #expect(settings.weightReminderEnabled == true)
        #expect(settings.weightReminderWeekday == nil)
        #expect(settings.weightReminderHour == 8)
        #expect(try context.fetch(FetchDescriptor<ClinicQuestion>()).map(\.text) == ["질문"])

        settings.weightReminderWeekday = 2
        try context.save()
        #expect(try context.fetch(FetchDescriptor<UserSettings>()).first?.weightReminderWeekday == 2)
    }

    /// V4 저장소를 지금 스키마로 열면 체중·제지방량이 남고 체지방률은 비어 있다 (D11, V4 → V5)
    @Test func schemaV4StoreMigratesToV5() throws {
        let (directory, url) = try diskStore()
        defer { try? FileManager.default.removeItem(at: directory) }

        try autoreleasepool {
            let schema = Schema(versionedSchema: SchemaV4.self)
            let v4 = try ModelContainer(
                for: schema,
                configurations: [ModelConfiguration(schema: schema, url: url, cloudKitDatabase: .none)]
            )
            let context = v4.mainContext
            let sample = SchemaV1.WeightSample()
            sample.measuredAt = TestCalendar.date(2026, 6, 26, 8)
            sample.kilograms = 75.6
            sample.sourceRaw = "healthKit"
            sample.leanBodyMassKg = 59.0
            context.insert(sample)
            try context.save()
        }

        let container = try ModelContainer.masense(url: copyStore(url, in: directory))
        let context = container.mainContext
        let sample = try #require(try context.fetch(FetchDescriptor<WeightSample>()).first)
        #expect(sample.kilograms == 75.6)
        #expect(sample.source == .healthKit)
        #expect(sample.leanBodyMassKg == 59.0)
        #expect(sample.bodyFatPercent == nil)

        sample.bodyFatPercent = 22.0
        try context.save()
        #expect(try context.fetch(FetchDescriptor<WeightSample>()).first?.bodyFatPercent == 22.0)
    }

    /// D20: 새 모델만 더해 V5 저장소의 기록이 그대로 남고 진료 기록을 넣을 수 있다
    @Test func schemaV5StoreMigratesToV6() throws {
        let (directory, url) = try diskStore()
        defer { try? FileManager.default.removeItem(at: directory) }

        try autoreleasepool {
            let schema = Schema(versionedSchema: SchemaV5.self)
            let v5 = try ModelContainer(
                for: schema,
                configurations: [ModelConfiguration(schema: schema, url: url, cloudKitDatabase: .none)]
            )
            v5.mainContext.insert(ClinicQuestion(text: "질문"))
            try v5.mainContext.save()
        }

        let container = try ModelContainer.masense(url: copyStore(url, in: directory))
        let context = container.mainContext
        #expect(try context.fetch(FetchDescriptor<ClinicQuestion>()).first?.text == "질문")
        let visit = ClinicVisit(visitedAt: TestCalendar.date(2026, 10, 24, 10))
        context.insert(visit)
        let result = LabResult(measuredAt: TestCalendar.date(2026, 10, 24), item: .ldl, value: 110, unit: "mg/dL")
        context.insert(result)
        result.visit = visit
        try context.save()
        #expect(try context.fetch(FetchDescriptor<ClinicVisit>()).first?.labResults?.first?.item == .ldl)
    }

    /// N-E3: V6 저장소의 습관 체크가 그대로 남고 메모를 넣을 수 있다
    @Test func schemaV6StoreMigratesToV7() throws {
        let (directory, url) = try diskStore()
        defer { try? FileManager.default.removeItem(at: directory) }

        try autoreleasepool {
            let schema = Schema(versionedSchema: SchemaV6.self)
            let v6 = try ModelContainer(
                for: schema,
                configurations: [ModelConfiguration(schema: schema, url: url, cloudKitDatabase: .none)]
            )
            let habit = SchemaV1.HabitCheck()
            habit.date = TestCalendar.date(2026, 10, 24)
            habit.water = true
            v6.mainContext.insert(habit)
            try v6.mainContext.save()
        }

        let container = try ModelContainer.masense(url: copyStore(url, in: directory))
        let context = container.mainContext
        let habit = try #require(try context.fetch(FetchDescriptor<HabitCheck>()).first)
        #expect(habit.water)
        #expect(habit.note == nil)
        habit.note = "진료 다녀옴"
        try context.save()
        #expect(try context.fetch(FetchDescriptor<HabitCheck>()).first?.note == "진료 다녀옴")
    }

    /// D28: 새 모델(받은 펜)만 더해 V7 저장소의 진료 기록이 그대로 남고 받은 펜을 넣을 수 있다
    @Test func schemaV7StoreMigratesToV8() throws {
        let (directory, url) = try diskStore()
        defer { try? FileManager.default.removeItem(at: directory) }
        let visitID = UUID()

        try autoreleasepool {
            let schema = Schema(versionedSchema: SchemaV7.self)
            let v7 = try ModelContainer(
                for: schema,
                configurations: [ModelConfiguration(schema: schema, url: url, cloudKitDatabase: .none)]
            )
            v7.mainContext.insert(ClinicVisit(id: visitID, visitedAt: TestCalendar.date(2026, 10, 31, 10), note: "다음엔 4주 뒤"))
            try v7.mainContext.save()
        }

        let container = try ModelContainer.masense(url: copyStore(url, in: directory))
        let context = container.mainContext
        #expect(try context.fetch(FetchDescriptor<ClinicVisit>()).first?.note == "다음엔 4주 뒤")
        context.insert(PenSupply(receivedAt: TestCalendar.date(2026, 10, 31, 10), packages: 1, prescriptionMemo: "메모 그대로", visitID: visitID))
        try context.save()
        let supply = try #require(try context.fetch(FetchDescriptor<PenSupply>()).first)
        #expect(supply.visitID == visitID)
        #expect(supply.prescriptionMemo == "메모 그대로")
    }

    /// D34: V8 저장소(관계가 옵셔널 아님)의 처방·투약·컨디션이 V9(옵셔널 관계, 저장 이름 그대로)로 그대로 넘어온다
    @Test func schemaV8StoreMigratesToV9WithOptionalRelationships() throws {
        let (directory, url) = try diskStore()
        defer { try? FileManager.default.removeItem(at: directory) }

        try autoreleasepool {
            let schema = Schema(versionedSchema: SchemaV8.self)
            let v8 = try ModelContainer(
                for: schema,
                configurations: [ModelConfiguration(schema: schema, url: url, cloudKitDatabase: .none)]
            )
            let context = v8.mainContext
            let prescription = SchemaV1.Prescription()
            prescription.startDate = TestCalendar.date(2026, 10, 11)
            prescription.penCount = 8
            prescription.dosesPerPen = 1
            context.insert(prescription)
            var fourthDose: SchemaV1.Dose?
            for (index, day) in [11, 18, 25, 31].enumerated() {
                let dose = SchemaV1.Dose()
                dose.administeredAt = TestCalendar.date(2026, 10, day, 20)
                dose.scheduledFor = TestCalendar.date(2026, 10, day, 20)
                dose.siteRaw = "abdomenUpperRight"
                dose.sequence = index + 1
                context.insert(dose)
                dose.prescription = prescription
                fourthDose = dose
            }
            let check = SchemaV1.ConditionCheck()
            check.checkedAt = TestCalendar.date(2026, 11, 1, 20)
            context.insert(check)
            check.dose = fourthDose
            context.insert(PenSupply(receivedAt: TestCalendar.date(2026, 10, 31), packages: 1))
            try context.save()
        }

        let container = try ModelContainer.masense(url: copyStore(url, in: directory))
        let context = container.mainContext
        let prescription = try #require(try context.fetch(FetchDescriptor<Prescription>()).first)
        #expect(prescription.penCount == 8)
        #expect(prescription.doses.map(\.sequence).sorted() == [1, 2, 3, 4])
        #expect(prescription.remainingDoses == 4)
        let fourth = try #require(prescription.doses.first { $0.sequence == 4 })
        #expect(fourth.conditionChecks.count == 1)
        #expect(try context.fetch(FetchDescriptor<PenSupply>()).count == 1)
        // 새 구조에서도 관계로 더하고 지울 수 있다
        fourth.conditionChecks.append(ConditionCheck(checkedAt: TestCalendar.date(2026, 11, 2, 20), window: .h48))
        try context.save()
        #expect(try context.fetch(FetchDescriptor<ConditionCheck>()).count == 2)
    }

    /// D54: V9 저장소가 V10(쉬는 기간 모델 추가)으로 그대로 넘어오고, 처방 스냅샷이 쉬는 기간을 함께 읽는다
    @Test func schemaV9StoreMigratesToV10WithTreatmentPause() throws {
        let (directory, url) = try diskStore()
        defer { try? FileManager.default.removeItem(at: directory) }

        try autoreleasepool {
            let schema = Schema(versionedSchema: SchemaV9.self)
            let v9 = try ModelContainer(
                for: schema,
                configurations: [ModelConfiguration(schema: schema, url: url, cloudKitDatabase: .none)]
            )
            let context = v9.mainContext
            context.insert(Prescription(startDate: TestCalendar.date(2026, 10, 16), penCount: 3, scheduledWeekday: 5, scheduledHour: 20))
            try context.save()
        }

        let container = try ModelContainer.masense(url: copyStore(url, in: directory))
        let context = container.mainContext
        let prescription = try #require(try context.fetch(FetchDescriptor<Prescription>()).first)
        #expect(prescription.penCount == 3)
        #expect(prescription.snapshot.pauses.isEmpty)

        TreatmentPause.start(in: context, now: TestCalendar.date(2026, 11, 1, 9), endsTreatment: false)
        #expect(prescription.snapshot.pauses.count == 1)
        #expect(TreatmentPause.active(in: context, now: TestCalendar.date(2026, 11, 2)) != nil)
        TreatmentPause.resume(in: context, now: TestCalendar.date(2026, 11, 9, 9))
        #expect(TreatmentPause.active(in: context, now: TestCalendar.date(2026, 11, 10)) == nil)
        #expect(prescription.snapshot.pauses.first?.end == TestCalendar.date(2026, 11, 9, 9))
    }

    /// A9 (1.0 출시 전): 첫 베타(V1, 1.0.0) 저장소에 모든 종류의 기록이 있을 때 지금 스키마로 한 번에 아홉 단계를 넘어와도
    /// 하나도 빠지지 않고, 넘어온 저장소에 쉬는 기간(V10)을 더해 저장한 뒤 다시 열어도(두 번째 실행) 그대로다
    @Test func schemaV1StoreWithEveryRecordSurvivesFullChainAndReopen() throws {
        let (directory, url) = try diskStore()
        defer { try? FileManager.default.removeItem(at: directory) }
        let day = { (d: Int) in TestCalendar.date(2026, 10, d, 20) }

        try autoreleasepool {
            let schema = Schema(versionedSchema: SchemaV1.self)
            let v1 = try ModelContainer(
                for: schema,
                configurations: [ModelConfiguration(schema: schema, url: url, cloudKitDatabase: .none)]
            )
            let context = v1.mainContext
            let settings = SchemaV1.UserSettings()
            settings.hasAcceptedRoleNotice = true
            settings.hasConfirmedAdult = true
            settings.eveningReminderHour = 21
            settings.reportDefaultPeriod = "weeks:4"
            context.insert(settings)
            let prescription = SchemaV1.Prescription()
            prescription.startDate = TestCalendar.date(2026, 10, 1, 9)
            prescription.penCount = 4
            prescription.dosesPerPen = 1
            prescription.doseLabel = "메모"
            prescription.nextClinicDate = TestCalendar.date(2026, 10, 29, 10)
            context.insert(prescription)
            var lastDose: SchemaV1.Dose?
            for (index, d) in [1, 8, 15].enumerated() {
                let dose = SchemaV1.Dose()
                dose.administeredAt = day(d)
                dose.scheduledFor = day(d)
                dose.siteRaw = index == 1 ? "thighLeft" : "abdomenUpperRight"
                dose.sequence = index + 1
                dose.note = index == 2 ? "왼쪽" : nil
                context.insert(dose)
                dose.prescription = prescription
                lastDose = dose
            }
            let check = SchemaV1.ConditionCheck()
            check.checkedAt = day(17)
            check.windowRaw = "h48"
            check.symptoms = [SymptomEntry(symptom: .nausea, severity: 1)]
            check.appetiteRaw = "reduced"
            context.insert(check)
            check.dose = lastDose
            let weight = SchemaV1.WeightSample()
            weight.measuredAt = day(16)
            weight.kilograms = 80.2
            weight.leanBodyMassKg = 55.5
            context.insert(weight)
            let habit = SchemaV1.HabitCheck()
            habit.date = TestCalendar.date(2026, 10, 16)
            habit.water = true
            habit.sleep = true
            context.insert(habit)
            context.insert(ProteinEntry(date: TestCalendar.date(2026, 10, 16), meal: .lunch, foods: [.tofu], estimatedGrams: 12))
            context.insert(StrengthSession(startedAt: day(16), durationMinutes: 25, kind: .walk, intensity: .light, source: .manual))
            try context.save()
        }

        // 첫 실행: V1 → V10
        let migratedURL = try copyStore(url, in: directory)
        try autoreleasepool {
            let container = try ModelContainer.masense(url: migratedURL)
            let context = container.mainContext
            let settings = try #require(try context.fetch(FetchDescriptor<UserSettings>()).first)
            #expect(settings.hasAcceptedRoleNotice && settings.hasConfirmedAdult)
            #expect(settings.eveningReminderHour == 21)
            #expect(settings.reportDefaultPeriod == "weeks:4")
            #expect(settings.heightCm == nil)
            let prescription = try #require(try context.fetch(FetchDescriptor<Prescription>()).first)
            #expect(prescription.doseLabel == "메모")
            #expect(prescription.nextClinicDate == TestCalendar.date(2026, 10, 29, 10))
            #expect(prescription.doses.map(\.sequence).sorted() == [1, 2, 3])
            #expect(prescription.remainingDoses == 1)
            let third = try #require(prescription.doses.first { $0.sequence == 3 })
            #expect(third.note == "왼쪽")
            #expect(third.conditionChecks.first?.symptoms == [SymptomEntry(symptom: .nausea, severity: 1)])
            #expect(third.conditionChecks.first?.appetite == .reduced)
            #expect(prescription.doses.first { $0.sequence == 2 }?.site == .thighLeft)
            let weight = try #require(try context.fetch(FetchDescriptor<WeightSample>()).first)
            #expect(weight.kilograms == 80.2)
            #expect(weight.leanBodyMassKg == 55.5)
            let habit = try #require(try context.fetch(FetchDescriptor<HabitCheck>()).first)
            #expect(habit.water && habit.sleep && !habit.fiber)
            #expect(try context.fetch(FetchDescriptor<ProteinEntry>()).first?.estimatedGrams == 12)
            #expect(try context.fetch(FetchDescriptor<StrengthSession>()).first?.durationMinutes == 25)
            #expect(try context.fetch(FetchDescriptor<ClinicQuestion>()).isEmpty)
            #expect(try context.fetch(FetchDescriptor<PenSupply>()).isEmpty)
            #expect(try context.fetch(FetchDescriptor<TreatmentPause>()).isEmpty)

            TreatmentPause.start(in: context, now: TestCalendar.date(2026, 10, 20, 9), endsTreatment: false)
            settings.heightCm = 170
            try context.save()
        }

        // 두 번째 실행: 이미 V10인 저장소를 다시 연다
        let container = try ModelContainer.masense(url: copyStore(migratedURL, in: directory, name: "Reopened.store"))
        let context = container.mainContext
        #expect(try context.fetch(FetchDescriptor<Dose>()).count == 3)
        #expect(try context.fetch(FetchDescriptor<ConditionCheck>()).count == 1)
        #expect(try context.fetch(FetchDescriptor<UserSettings>()).first?.heightCm == 170)
        #expect(TreatmentPause.active(in: context, now: TestCalendar.date(2026, 10, 21)) != nil)
        let prescription = try #require(try context.fetch(FetchDescriptor<Prescription>()).first)
        #expect(prescription.snapshot.pauses.count == 1)
    }

    /// D34: CloudKit 규칙 — 모든 관계가 옵셔널 (빌드 33 실기기 오류 134060의 원인)
    @Test func allRelationshipsAreOptionalForCloudKit() throws {
        let container = try ModelContainer.masense(inMemory: true)
        for entity in container.schema.entities {
            for relationship in entity.relationships {
                #expect(relationship.isOptional, "\(entity.name).\(relationship.name)")
            }
        }
    }

    /// 이전 버전 컨테이너가 아직 파일을 붙잡고 있으면 같은 파일의 이전(migration)이 독점 잠금을 기다리다 멈출 수 있다.
    /// 저장한 파일(본 파일·-wal·-shm)을 새 위치로 복사해 그 사본을 연다 (앱에서는 컨테이너가 하나라 해당 없음)
    private func copyStore(_ url: URL, in directory: URL, name: String = "Migrated.store") throws -> URL {
        let migratedURL = directory.appendingPathComponent(name)
        for suffix in StoreLocation.fileSuffixes {
            let source = URL(fileURLWithPath: url.path + suffix)
            if FileManager.default.fileExists(atPath: source.path) {
                try FileManager.default.copyItem(at: source, to: URL(fileURLWithPath: migratedURL.path + suffix))
            }
        }
        return migratedURL
    }

    /// 규칙 2: 모든 저장 속성에 기본값이 있어 인자 없이도 만들 수 있다 (UserSettings)
    @Test func settingsDefaults() throws {
        let container = try ModelContainer.masense(inMemory: true)
        let settings = try UserSettings.current(in: container.mainContext)
        #expect(settings.reportTheme == "midnight")
        #expect(settings.reportDefaultPeriod == nil)
        #expect(settings.eveningReminderHour == 20)
        #expect(settings.heightCm == nil)
        #expect(settings.weightReminderEnabled)
        #expect(settings.weightReminderHour == 8)
        #expect(settings.weightReminderMinute == 0)
    }
}
