import Foundation
import SwiftData
import Testing

@testable import Masense

// M0 더미 테스트. 스키마가 열리는지와 디자인 토큰이 문서 값과 같은지만 확인한다.
struct MasenseSmokeTests {
    @Test func currentSchemaOpensInMemory() throws {
        let container = try ModelContainer.masense(inMemory: true)
        let modelNames = Set(container.schema.entities.map(\.name))
        #expect(modelNames == [
            "Prescription", "Dose", "ConditionCheck", "WeightSample", "UserSettings",
            "ProteinEntry", "StrengthSession", "HabitCheck", "ClinicQuestion",
            "ClinicVisit", "LabResult", "ClinicPhoto", "PenSupply", "TreatmentPause",
        ])
    }

    @Test func spacingTokensFollowFourPointGrid() {
        #expect(Spacing.s1 == 4)
        #expect(Spacing.s5 == 24)
        #expect(Spacing.s7 == 48)
        #expect(Radius.card == 20)
    }

    @Test func prescriptionDerivedValues() {
        let prescription = Prescription(
            startDate: .now,
            penCount: 3,
            dosesPerPen: 4,
            scheduledWeekday: 5,
            scheduledHour: 20
        )
        #expect(prescription.totalDoses == 12)
        #expect(prescription.remainingDoses == 12)
        #expect(prescription.scheduledTime.hour == 20)
        #expect(prescription.scheduledTime.minute == 0)
    }

    @Test func bodySiteGroups() {
        #expect(BodySite.abdomenLowerRight.group == .abdomen)
        #expect(BodySite.thighLeft.group == .thigh)
        #expect(BodySite.upperArmRight.group == .upperArm)
        #expect(BodySite.allCases.count == 8)
    }

    @Test func symptomSeverityIsClamped() {
        #expect(SymptomEntry(symptom: .nausea, severity: 9).severity == 3)
        #expect(SymptomEntry(symptom: .nausea, severity: -1).severity == 0)
    }
}

// D40 의견 메일: 받는 주소·제목에 버전, 본문에 기기
struct FeedbackMailTests {
    @Test func feedbackMailHasAddressVersionAndDevice() throws {
        let url = try #require(AppConfig.feedbackMailURL(device: "iPhone", systemVersion: "27.1"))
        #expect(url.scheme == "mailto")
        let components = try #require(URLComponents(url: url, resolvingAgainstBaseURL: false))
        #expect(components.path == AppConfig.feedbackEmail)
        let subject = components.queryItems?.first { $0.name == "subject" }?.value ?? ""
        let body = components.queryItems?.first { $0.name == "body" }?.value ?? ""
        #expect(subject.contains(AppConfig.appVersionWithBuild))
        #expect(body.contains("iPhone") && body.contains("27.1"))
    }

    /// B4: 환경 정보 줄이 본문 아래에 붙는다 (건강 기록은 넣지 않는다)
    @Test func feedbackMailAppendsDeviceDetails() throws {
        let url = try #require(AppConfig.feedbackMailURL(device: "iPhone17,1", systemVersion: "27.1", details: ["ko-KR · KR · text L · iCloud on"]))
        let components = try #require(URLComponents(url: url, resolvingAgainstBaseURL: false))
        let body = components.queryItems?.first { $0.name == "body" }?.value ?? ""
        #expect(body.hasSuffix("iPhone17,1 · iOS 27.1 · 마선생 \(AppConfig.appVersionWithBuild)\nko-KR · KR · text L · iCloud on"))
    }
}

// D48 오픈 베타 동안 무료
struct OpenBetaUnlockTests {
    @Test func proUnlockedDuringOpenBetaOrWhenPurchased() {
        #expect(AppConfig.isProUnlocked(hasPurchased: true))
        #expect(AppConfig.isProUnlocked(hasPurchased: false) == (AppConfig.isOpenBeta || AppConfig.isLaunchFree))
    }

    // D56 1.0은 구매 없이 리포트 PDF·테마를 연다
    @Test func launchFreeUnlocksWithoutPurchase() {
        #expect(AppConfig.isLaunchFree)
        #expect(!AppConfig.isOpenBeta)
        #expect(AppConfig.isProUnlocked(hasPurchased: false))
    }
}

// D55: 영어 화면·영어 리포트의 단수·복수 ("1 days before" → "1 day before")
struct EnglishPluralTests {
    private let en = Locale(identifier: "en_US")

    @Test func countsUseSingularForOne() throws {
        let bundle = try #require(ReportLanguage.englishBundle)
        #expect(String(localized: "settings.daysBefore \(1)", bundle: bundle, locale: en) == "1 day before")
        #expect(String(localized: "settings.daysBefore \(3)", bundle: bundle, locale: en) == "3 days before")
        #expect(String(localized: "history.condition.summary \(1) \("Mild")", bundle: bundle, locale: en) == "1 symptom, up to Mild")
        #expect(String(localized: "history.condition.summary \(2) \("Mild")", bundle: bundle, locale: en) == "2 symptoms, up to Mild")
        #expect(String(localized: "refill.remaining.pens \(1) \(5)", bundle: bundle, locale: en) == "1 → 5 pens")
    }
}
