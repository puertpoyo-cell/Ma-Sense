import SwiftData
import SwiftUI
import UIKit
import UniformTypeIdentifiers
import UserNotifications

/// S6 설정. 처방 · 알림 · 연동 · 구매 · 데이터 · 정보. 리포트 섹션(테마·기본 기간)은 M1-d.
struct SettingsView: View {
    @Environment(\.modelContext) private var context
    @Query private var settingsList: [UserSettings]

    var body: some View {
        Group {
            if let settings = settingsList.first {
                SettingsForm(settings: settings)
            } else {
                MidnightBackground()
            }
        }
        .navigationTitle("settings.title")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            // 설정 레코드가 없으면 기본값으로 만든다
            if settingsList.isEmpty {
                _ = try? UserSettings.current(in: context)
                try? context.save()
            }
        }
    }
}

private struct SettingsForm: View {
    @Bindable var settings: UserSettings

    private enum Sheet: Identifiable {
        case editPrescription, newPrescription, roleNotice
        /// `result`는 DEBUG 스크린샷용 결과 화면 미리보기
        case importFile(ExportDocument, result: ExportCodec.ImportResult? = nil)

        var id: String {
            switch self {
            case .editPrescription: "editPrescription"
            case .newPrescription: "newPrescription"
            case .roleNotice: "roleNotice"
            case .importFile: "importFile"
            }
        }
    }

    @Environment(\.modelContext) private var context
    @Environment(\.services) private var services
    @Environment(\.calendar) private var calendar
    @Environment(\.openURL) private var openURL
    @Environment(\.restartOnboarding) private var restartOnboarding
    @Query(filter: #Predicate<Prescription> { $0.isActive })
    private var activePrescriptions: [Prescription]
    @Query(filter: #Predicate<Prescription> { !$0.isActive })
    private var pastPrescriptions: [Prescription]
    @Query(sort: \WeightSample.measuredAt, order: .reverse)
    private var weights: [WeightSample]

    @State private var sheet: Sheet?
    @State private var notificationStatus: UNAuthorizationStatus = .notDetermined
    @State private var product: StoreProductInfo?
    @State private var storeNotice: LocalizedStringKey?
    @State private var exportURL: URL?
    /// N-I2 검사지 사진 파일들
    @State private var photoURLs: [URL]?
    /// N-I3 마지막 내보내기
    @AppStorage(ExportService.lastExportKey) private var lastExportInterval: Double = 0
    @Query private var clinicPhotos: [ClinicPhoto]
    #if DEBUG
    @State private var schemaResult: String?
    #endif
    @Query private var allDoses: [Dose]
    /// R29 쉬는 기간 (D54)
    @Query(sort: \TreatmentPause.startDate) private var pauses: [TreatmentPause]
    @State private var confirmsPause = false
    /// B4 메일 앱이 없을 때 주소를 복사했다고 알린다
    @State private var showsMailFallback = false
    @State private var confirmsDelete = false
    @State private var confirmsDeleteAgain = false
    @State private var importsFile = false
    @State private var importError: ExportCodec.ImportError?
    /// 바디맵 그림 (D13). 기기 화면 상태라 UserDefaults
    @AppStorage("bodyMap.figure") private var bodyFigureRaw = BodyFigurePreference.automatic.rawValue

    private var prescription: Prescription? { activePrescriptions.first }

    /// 알림에 영향을 주는 설정. 바뀌면 알림을 다시 등록한다 (R4)
    private var notificationSignature: [Int] {
        [
            settings.reminderEnabled ? 1 : 0,
            settings.eveningReminderHour,
            settings.conditionCheckEnabled ? 1 : 0,
            settings.clinicReminderDaysBefore,
            settings.exhaustionReminderDosesLeft,
            settings.weightReminderEnabled ? 1 : 0,
            settings.weightReminderWeekday ?? 0,
            settings.weightReminderHour,
            settings.weightReminderMinute,
        ]
    }

    var body: some View {
        Form {
            prescriptionSection
            notificationSection
            bodySection
            proteinSection
            if services.healthKit.isAvailable {
                healthSection
            }
            coachSection
            reportSection
            purchaseSection
            dataSection
            infoSection
            creditSection
        }
        .scrollContentBackground(.hidden)
        .midnightBackground()
        .foregroundStyle(Color.ink)
        .onChange(of: notificationSignature) {
            try? context.save()
            Task { await services.refreshReminders(context: context) }
        }
        .task {
            notificationStatus = await services.notifications.authorizationStatus()
            product = await services.store.loadProduct()
            settings.hasPurchasedPro = await services.store.refreshEntitlement()
        }
        #if DEBUG
        // 스토어 응답을 기다리지 않게 따로 연다. 화면 전환이 끝난 뒤에 띄운다
        .task {
            try? await Task.sleep(for: .seconds(1))
            openImportForScreenshot()
        }
        #endif
        .sheet(item: $sheet) { sheet in
            switch sheet {
            case .editPrescription: PrescriptionSheet(editing: prescription)
            case .newPrescription: PrescriptionSheet()
            case .roleNotice: RoleNoticeSheet()
            case let .importFile(document, result): ImportSheet(document: document, result: result)
            }
        }
        .fileImporter(isPresented: $importsFile, allowedContentTypes: [.masenseExport, .json]) { selection in
            readImportFile(selection)
        }
        .alert("settings.info.feedback.noMail", isPresented: $showsMailFallback) {
            Button("action.ok") {}
        } message: {
            Text("settings.info.feedback.copied \(AppConfig.feedbackEmail)")
        }
        .alert("import.error.title", isPresented: showsImportError) {
            Button("action.ok") {}
        } message: {
            Text(importErrorMessage)
        }
        .confirmationDialog("settings.pause.dialog.title", isPresented: $confirmsPause, titleVisibility: .visible) {
            Button("settings.pause.option.pause") { startPause(endsTreatment: false) }
            Button("settings.pause.option.end") { startPause(endsTreatment: true) }
            Button("action.cancel", role: .cancel) {}
        } message: {
            Text("settings.pause.dialog.message")
        }
        .confirmationDialog("settings.data.deleteAll.confirm1", isPresented: $confirmsDelete, titleVisibility: .visible) {
            Button("settings.data.deleteAll.continue") { confirmsDeleteAgain = true }
            Button("action.cancel", role: .cancel) {}
        }
        .alert("settings.data.deleteAll.confirm2", isPresented: $confirmsDeleteAgain) {
            Button("settings.data.deleteAll.final") { deleteAll() }
            Button("action.cancel", role: .cancel) {}
        } message: {
            Text("settings.data.deleteAll.message")
        }
    }

    // MARK: 의견 보내기 (B4)

    /// 메일 본문 아래에 기기 모델 식별자("iPhone17,1")·언어·글자 크기·iCloud 상태를 채운다. 건강 기록은 넣지 않는다.
    /// 메일 앱이 없으면 주소를 복사하고 알린다
    private func sendFeedback() {
        guard let url = AppConfig.feedbackMailURL(
            device: Self.deviceModelIdentifier,
            systemVersion: UIDevice.current.systemVersion,
            details: feedbackDetails
        ) else { return }
        openURL(url) { accepted in
            if !accepted {
                UIPasteboard.general.string = AppConfig.feedbackEmail
                showsMailFallback = true
            }
        }
    }

    private var feedbackDetails: [String] {
        let language = Locale.preferredLanguages.first ?? Locale.current.identifier
        let region = Locale.current.region?.identifier ?? "-"
        let textSize = UIApplication.shared.preferredContentSizeCategory.rawValue
            .replacingOccurrences(of: "UICTContentSizeCategory", with: "")
        let iCloud = AppConfig.cloudSyncActive ? "on" : (AppConfig.cloudSyncFailure == nil ? "off" : "failed")
        return ["\(language) · \(region) · text \(textSize) · iCloud \(iCloud)"]
    }

    /// "iPhone17,1" 같은 하드웨어 식별자. 시뮬레이터면 흉내 내는 기기
    static var deviceModelIdentifier: String {
        if let simulated = ProcessInfo.processInfo.environment["SIMULATOR_MODEL_IDENTIFIER"] { return simulated }
        var info = utsname()
        uname(&info)
        let identifier = withUnsafeBytes(of: &info.machine) { buffer in
            String(decoding: buffer.prefix { $0 != 0 }, as: UTF8.self)
        }
        return identifier.isEmpty ? UIDevice.current.model : identifier
    }

    // MARK: 처방

    private var prescriptionSection: some View {
        Section {
            if let prescription {
                LabeledContent("prescription.weekday") {
                    Text(scheduleText(prescription))
                }
                LabeledContent("settings.prescription.remaining") {
                    Text("today.remaining \(prescription.remainingDoses) \(prescription.totalDoses)")
                        .monospacedDigit()
                }
                // 펜 그림 (R13-1, D7)
                PenGauge(
                    status: PrescriptionRules.penStatus(p: prescription.snapshot, doses: prescription.doseSnapshots),
                    tint: Color.prescription(slot: (activePrescriptions + pastPrescriptions).colorSlots[prescription.id] ?? 0)
                )
                .padding(.vertical, Spacing.s2)
                if let clinic = prescription.nextClinicDate {
                    LabeledContent("prescription.nextClinic") {
                        Text(clinic.formatted(.dateTime.month(.defaultDigits).day().weekday(.abbreviated)))
                    }
                }
                if let memo = prescription.doseLabel {
                    // 메모는 해석하지 않고 적은 그대로 보여 준다 (COMPLIANCE.md 2.2)
                    LabeledContent("prescription.memo") {
                        Text(verbatim: memo)
                    }
                }
                Button("settings.prescription.edit") { sheet = .editPrescription }
                // R29 (D54) 치료 쉬기·마침. 쉬는 동안 투약 알림을 멈추고 빠진 주를 누락으로 세지 않는다
                if let pause = pauses.last(where: { $0.endDate == nil }) {
                    LabeledContent(LocalizedStringKey(pause.endsTreatment ? "settings.pause.endedSince" : "settings.pause.since")) {
                        Text(pause.startDate.formatted(.dateTime.month(.defaultDigits).day().weekday(.abbreviated)))
                    }
                    Button("today.paused.resume") { resumePause() }
                } else {
                    Button("settings.pause.start") { confirmsPause = true }
                }
            } else {
                Text("today.empty.noPrescription")
                    .foregroundStyle(Color.inkSecondary)
            }
            Button("settings.prescription.new") { sheet = .newPrescription }
            let history = PrescriptionHistory.rows(activePrescriptions + pastPrescriptions)
            if !history.isEmpty {
                DisclosureGroup("settings.prescription.history") {
                    ForEach(history) { row in
                        PrescriptionHistoryRowView(row: row)
                    }
                }
            }
        } header: {
            SectionHeaderText("settings.section.prescription")
        }
        .frostRow()
    }

    private func startPause(endsTreatment: Bool) {
        TreatmentPause.start(in: context, now: Date(), endsTreatment: endsTreatment)
        Task { await services.refreshReminders(context: context) }
    }

    private func resumePause() {
        TreatmentPause.resume(in: context, now: Date())
        Task { await services.refreshReminders(context: context) }
    }

    private func scheduleText(_ p: Prescription) -> String {
        let day = calendar.weekdaySymbols[safe: p.scheduledWeekday - 1] ?? ""
        let time = calendar.date(bySettingHour: p.scheduledHour, minute: p.scheduledMinute, second: 0, of: p.startDate)
        return [day, time?.formatted(date: .omitted, time: .shortened) ?? ""].joined(separator: " ")
    }

    // MARK: 알림

    @AppStorage(CoachNotificationSetting.key) private var coachNotificationsOn = true

    private var notificationSection: some View {
        Section {
            switch notificationStatus {
            case .denied:
                NoticeLine("settings.notifications.denied")
                Button("settings.openSystemSettings") {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                }
            case .notDetermined:
                Button("onboarding.permissions.notifications") {
                    Task {
                        _ = await services.notifications.requestAuthorization()
                        notificationStatus = await services.notifications.authorizationStatus()
                        await services.refreshReminders(context: context)
                    }
                }
            default:
                EmptyView()
            }

            Toggle("settings.notifications.dose", isOn: $settings.reminderEnabled)
            Stepper(value: $settings.eveningReminderHour, in: 12...23) {
                LabeledContent("settings.notifications.evening") {
                    Text(hourText(settings.eveningReminderHour)).monospacedDigit()
                }
            }
            .disabled(!settings.reminderEnabled)
            Toggle("settings.notifications.condition", isOn: $settings.conditionCheckEnabled)
            Stepper(value: $settings.clinicReminderDaysBefore, in: 0...7) {
                LabeledContent("settings.notifications.clinic") {
                    if settings.clinicReminderDaysBefore == 0 {
                        Text("settings.sameDay")
                    } else {
                        Text("settings.daysBefore \(settings.clinicReminderDaysBefore)").monospacedDigit()
                    }
                }
            }
            Stepper(value: $settings.exhaustionReminderDosesLeft, in: 0...4) {
                LabeledContent("settings.notifications.exhaustion") {
                    Text("settings.dosesLeft \(settings.exhaustionReminderDosesLeft)").monospacedDigit()
                }
            }
            .disabled(!settings.reminderEnabled)

            // D7 주 1회 체중 기록 알림 (R4-2)
            Toggle("settings.notifications.weight", isOn: $settings.weightReminderEnabled)
            Picker("settings.notifications.weight.weekday", selection: $settings.weightReminderWeekday) {
                Text("settings.notifications.weight.sameAsDose").tag(Int?.none)
                ForEach(1...7, id: \.self) { weekday in
                    Text(verbatim: calendar.weekdaySymbols[safe: weekday - 1] ?? "").tag(Int?.some(weekday))
                }
            }
            .disabled(!settings.weightReminderEnabled)
            DatePicker("settings.notifications.weight.time", selection: weightReminderTime, displayedComponents: .hourAndMinute)
                .disabled(!settings.weightReminderEnabled)

            // D47 마선생 알림: 할 일이 생긴 날에만, 하루 하나 (기본 켬)
            Toggle("settings.notifications.coach", isOn: $coachNotificationsOn)
                .onChange(of: coachNotificationsOn) {
                    Task { await services.refreshReminders(context: context) }
                }
        } header: {
            SectionHeaderText("settings.section.notifications")
        } footer: {
            Text("settings.notifications.coach.footer")
        }
        .frostRow()
    }

    /// 체중 알림 시각을 오늘 날짜의 시각으로 바꿔 DatePicker에 넘긴다 (저장은 시·분만)
    private var weightReminderTime: Binding<Date> {
        Binding(
            get: {
                calendar.date(
                    bySettingHour: settings.weightReminderHour,
                    minute: settings.weightReminderMinute,
                    second: 0,
                    of: calendar.startOfDay(for: .now)
                ) ?? .now
            },
            set: { date in
                let parts = calendar.dateComponents([.hour, .minute], from: date)
                settings.weightReminderHour = parts.hour ?? 8
                settings.weightReminderMinute = parts.minute ?? 0
            }
        )
    }

    private func hourText(_ hour: Int) -> String {
        let date = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: calendar.startOfDay(for: .now)) ?? .now
        return date.formatted(date: .omitted, time: .shortened)
    }

    // MARK: 신체 정보 (D5, R14)

    private var bodySection: some View {
        Section {
            LabeledContent("settings.body.height") {
                HStack(spacing: Spacing.s1) {
                    TextField("settings.body.height.placeholder", value: $settings.heightCm, format: .number.precision(.fractionLength(0...1)))
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .monospacedDigit()
                    Text(verbatim: "cm").foregroundStyle(Color.inkSecondary)
                }
            }
            // D13: 건강 앱의 성별을 따르고, 없으면 남성 그림
            Picker("settings.body.figure", selection: $bodyFigureRaw) {
                ForEach(BodyFigurePreference.allCases, id: \.self) { item in
                    Text(LocalizedStringKey("settings.body.figure." + item.rawValue)).tag(item.rawValue)
                }
            }
        } header: {
            SectionHeaderText("settings.section.body")
        } footer: {
            VStack(alignment: .leading, spacing: Spacing.s1) {
                Text("settings.body.height.footer")
                Text("settings.body.figure.footer")
            }
        }
        .frostRow()
    }

    // MARK: 마선생 (N-G3)

    @AppStorage(CoachPopupCenter.frequencyKey) private var coachFrequencyRaw = CoachPopupCenter.Frequency.often.rawValue
    /// D42 말투 (순한맛·매운맛)
    @AppStorage(CoachTone.key) private var coachToneRaw = CoachTone.mild.rawValue

    private var coachSection: some View {
        Section {
            Picker("settings.coach.frequency", selection: $coachFrequencyRaw) {
                ForEach(CoachPopupCenter.Frequency.allCases, id: \.self) { item in
                    Text(LocalizedStringKey("settings.coach.frequency." + item.rawValue)).tag(item.rawValue)
                }
            }
            Picker("settings.coach.tone", selection: $coachToneRaw) {
                ForEach(CoachTone.allCases, id: \.self) { item in
                    Text(LocalizedStringKey("settings.coach.tone." + item.rawValue)).tag(item.rawValue)
                }
            }
            HStack(spacing: Spacing.s3) {
                CoachFace(size: 40)
                Text(LocalizedStringKey("settings.coach.tone.preview." + coachToneRaw))
                    .font(Typography.caption)
                    .foregroundStyle(Color.inkSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)
        } header: {
            SectionHeaderText("settings.section.coach")
        } footer: {
            Text("settings.coach.footer")
        }
        .frostRow()
    }

    // MARK: 단백질 (M2, R9)

    private var proteinSection: some View {
        Section {
            // 목표는 사용자·의료진이 정해 입력한다. 앱이 기본값을 제안하지 않는다
            LabeledContent("settings.protein.target") {
                HStack(spacing: Spacing.s1) {
                    TextField("settings.protein.target.placeholder", value: $settings.proteinTargetGrams, format: .number)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                        .monospacedDigit()
                    Text(verbatim: "g").foregroundStyle(Color.inkSecondary)
                }
            }
            // 권고 범위는 출처가 정해진 뒤에만 보인다 (COMPLIANCE.md 2.2)
            if let source = AppConfig.proteinGuideSource, let weight = guideWeight {
                let range = ProteinRules.proteinGuideRange(weightKg: weight)
                LabeledContent("settings.protein.guideRange") {
                    Text("protein.range \(range.lowerBound) \(range.upperBound)").monospacedDigit()
                }
                Text("settings.protein.guideWeight \(ReportBuilder.kilograms(weight))")
                    .font(Typography.caption)
                    .foregroundStyle(Color.inkSecondary)
                NoticeLine("protein.guide")
                Text(LocalizedStringKey(source))
                    .font(Typography.caption)
                    .foregroundStyle(Color.inkTertiary)
            }
        } header: {
            SectionHeaderText("settings.section.protein")
        } footer: {
            VStack(alignment: .leading, spacing: Spacing.s1) {
                Text("protein.noTarget.hint")
                Text("protein.estimateNote")
            }
        }
        .frostRow()
        .onChange(of: settings.proteinTargetGrams) {
            if let value = settings.proteinTargetGrams, value <= 0 {
                settings.proteinTargetGrams = nil
            }
            try? context.save()
        }
    }

    /// 안내 계산용 체중: 직접 정한 값, 없으면 최근 체중
    private var guideWeight: Double? {
        settings.bodyWeightForGuideKg ?? HealthCache.shared.weights(adding: weights.map(\.snapshot)).last?.kilograms
    }

    // MARK: 연동 (Info.plist 키가 있을 때만)

    private var healthSection: some View {
        Section {
            LabeledContent("settings.health.status") {
                Text(LocalizedStringKey(settings.healthKitAuthorized ? "settings.health.connected" : "settings.health.notConnected"))
            }
            Button(LocalizedStringKey(settings.healthKitAuthorized ? "settings.health.sync" : "onboarding.permissions.health")) {
                Task { await connectHealth() }
            }
        } header: {
            SectionHeaderText("settings.section.health")
        } footer: {
            // 심사 2.5.1: HealthKit을 쓴다는 것과 읽는 항목을 화면에 밝힌다
            Text("settings.health.footer")
        }
        .frostRow()
    }

    private func connectHealth() async {
        let granted = (try? await services.healthKit.requestReadAuthorization()) ?? false
        settings.healthKitAuthorized = granted
        if granted {
            try? await HealthSyncService.syncAll(reader: services.healthKit, context: context)
        }
        try? context.save()
    }

    // MARK: 리포트 (테마는 구매 후)

    private var reportSection: some View {
        Section {
            Picker("settings.report.theme", selection: $settings.reportTheme) {
                ForEach(ReportTheme.allCases) { theme in
                    Text(LocalizedStringKey(theme.titleKey)).tag(theme.rawValue)
                }
            }
            .disabled(!AppConfig.isProUnlocked(hasPurchased: settings.hasPurchasedPro))
            LabeledContent("settings.report.accent") {
                RoundedRectangle(cornerRadius: 3)
                    .fill(ReportPage.accent(forTheme: settings.reportTheme))
                    .frame(width: 44, height: 8)
                    .accessibilityHidden(true)
            }
            // 리포트 탭을 열 때 처음 선택되는 기간 (R12). 구매와 무관
            Picker("settings.report.defaultPeriod", selection: reportPeriodSelection) {
                Text("settings.report.defaultPeriod.auto").tag(Self.automaticPeriod)
                Text("report.period.sinceClinic").tag(ReportPeriod.sinceClinic.storageValue)
                ForEach(ReportPeriod.weekChoices, id: \.self) { weeks in
                    Text("report.period.weeks \(weeks)").tag(ReportPeriod.weeks(weeks).storageValue)
                }
            }
        } header: {
            SectionHeaderText("settings.section.report")
        } footer: {
            VStack(alignment: .leading, spacing: Spacing.s1) {
                Text("settings.report.defaultPeriod.footer")
                if !AppConfig.isProUnlocked(hasPurchased: settings.hasPurchasedPro) {
                    Text("settings.report.themeLocked")
                }
            }
        }
        .frostRow()
        .onChange(of: settings.reportTheme) { try? context.save() }
        .onChange(of: settings.reportDefaultPeriod) { try? context.save() }
    }

    private static let automaticPeriod = "auto"

    /// nil(자동)을 Picker 태그로 다루기 위한 연결
    private var reportPeriodSelection: Binding<String> {
        Binding(
            get: { settings.reportDefaultPeriod ?? Self.automaticPeriod },
            set: { settings.reportDefaultPeriod = $0 == Self.automaticPeriod ? nil : $0 }
        )
    }

    // MARK: 구매

    private var purchaseSection: some View {
        Section {
            if settings.hasPurchasedPro {
                Text("settings.purchase.owned")
            } else if AppConfig.isLaunchFree {
                // D56 1.0은 구매 없이 무료
                Text("settings.purchase.launchFree")
            } else if AppConfig.isOpenBeta {
                // D48 오픈 베타 동안 무료
                Text("settings.purchase.openBetaFree")
            } else if let product {
                Button {
                    Task { await purchase() }
                } label: {
                    LabeledContent {
                        Text(verbatim: product.displayPrice).monospacedDigit()
                    } label: {
                        Text(verbatim: product.displayName)
                    }
                }
            }
            if !AppConfig.isLaunchFree {
                Button("settings.purchase.restore") {
                    Task { await restore() }
                }
            }
            if let storeNotice {
                NoticeLine(storeNotice)
            }
        } header: {
            SectionHeaderText("settings.section.purchase")
        } footer: {
            Text("settings.purchase.footer")
        }
        .frostRow()
    }

    private func purchase() async {
        do {
            settings.hasPurchasedPro = try await services.store.purchase() || settings.hasPurchasedPro
            storeNotice = nil
        } catch {
            storeNotice = "settings.purchase.failed"
        }
        try? context.save()
    }

    private func restore() async {
        do {
            settings.hasPurchasedPro = try await services.store.restore()
            storeNotice = settings.hasPurchasedPro ? nil : "settings.purchase.nothingToRestore"
        } catch {
            storeNotice = "settings.purchase.failed"
        }
        try? context.save()
    }

    // MARK: 데이터

    private var dataSection: some View {
        Section {
            if let exportURL {
                ShareLink(item: exportURL) {
                    Label("settings.data.share", systemImage: "square.and.arrow.up")
                }
                .simultaneousGesture(TapGesture().onEnded { lastExportInterval = Date().timeIntervalSinceReferenceDate })
            } else {
                Button("settings.data.export") {
                    exportURL = try? ExportService.writeExportFile(context: context)
                }
            }
            // N-I2: 검사지 사진은 JSON에 없으므로 따로 (사진 있을 때만)
            if !clinicPhotos.isEmpty {
                if let photoURLs, !photoURLs.isEmpty {
                    ShareLink(items: photoURLs) {
                        Label("settings.data.sharePhotos \(photoURLs.count)", systemImage: "square.and.arrow.up")
                    }
                } else {
                    Button("settings.data.exportPhotos \(clinicPhotos.count)") {
                        photoURLs = try? ExportService.writeClinicPhotoFiles(context: context, calendar: calendar)
                    }
                }
            }
            Button("settings.data.import") { importsFile = true }
            // 빨강 금지: destructive 역할 대신 일반 버튼 + 2단계 확인
            Button("settings.data.deleteAll") { confirmsDelete = true }
            #if DEBUG
            // D26 개발용: iCloud 개발 환경에 스키마 만들기 (실기기 DEBUG 빌드에서 한 번, TESTFLIGHT.md 7)
            Button {
                do {
                    try CloudKitSchemaInitializer.run()
                    schemaResult = "CloudKit schema created. Deploy it in CloudKit Console."
                } catch {
                    schemaResult = "CloudKit schema failed: \(error.localizedDescription)"
                }
            } label: {
                Text(verbatim: "CloudKit schema (dev)")
            }
            if let schemaResult {
                Text(verbatim: schemaResult)
                    .font(Typography.caption)
                    .foregroundStyle(Color.inkSecondary)
            }
            #endif
        } header: {
            SectionHeaderText("settings.section.data")
        } footer: {
            // 내보내기 전 한 줄 안내 (EXPORT_FORMAT.md 보안·프라이버시)
            VStack(alignment: .leading, spacing: Spacing.s2) {
                Text("settings.data.export.notice")
                Text("data.local")
                // D26 iCloud 동기화 안내
                if AppConfig.cloudSyncActive {
                    Text("settings.data.sync")
                } else if AppConfig.iCloudSyncEnabled, let failure = AppConfig.cloudSyncFailure {
                    // D26-1: iCloud로 열지 못해 이 기기에만 저장 중. 원인 파악용으로 오류 앞부분을 보인다
                    Text("settings.data.syncFailed")
                    // D26-2: 오류 전체를 한 번에 복사 (화면에는 앞부분만)
                    Button("settings.data.syncFailed.copy") { UIPasteboard.general.string = failure }
                        .font(Typography.label)
                    Text(verbatim: String(failure.prefix(1200)))
                        .font(.caption2.monospaced())
                        .textSelection(.enabled)
                }
                // N-I3: 마지막 내보내기와 30일 안내 (D26 iCloud를 켠 뒤에도 Apple ID·iCloud를 바꿀 때를 대비한 백업)
                if lastExportInterval > 0 {
                    Text("settings.data.lastExport \(Date(timeIntervalSinceReferenceDate: lastExportInterval).formatted(.dateTime.year().month(.defaultDigits).day()))")
                }
                if ExportService.backupNoticeNeeded(
                    lastExport: lastExportInterval > 0 ? Date(timeIntervalSinceReferenceDate: lastExportInterval) : nil,
                    hasRecords: !allDoses.isEmpty,
                    now: .now,
                    calendar: calendar
                ) {
                    Text("settings.data.backupNotice")
                }
            }
        }
        .frostRow()
    }

    /// 형식·버전을 먼저 확인하고(규칙 1~3), 맞으면 방식을 고르는 시트를 연다
    private func readImportFile(_ selection: Result<URL, Error>) {
        do {
            let document = try ExportService.readFile(at: selection.get())
            sheet = .importFile(document)
        } catch let error as ExportCodec.ImportError {
            importError = error
        } catch {
            importError = .unreadable
        }
    }

    #if DEBUG
    /// 실행 인자 `-route sheet.import`, `sheet.import.result` (ScreenshotRoute). 표본 데이터를 내보낸 문서로 시트를 연다
    private func openImportForScreenshot() {
        guard let route = ScreenshotRoute.current, route == .importSheet || route == .importResult,
              let document = try? ExportService.makeDocument(context: context, now: Date())
        else { return }
        let result = route == .importResult ? ExportCodec.importPlan(document, mode: .replace, existingIDs: []).result : nil
        sheet = .importFile(document, result: result)
    }
    #endif

    private var showsImportError: Binding<Bool> {
        Binding(get: { importError != nil }, set: { if !$0 { importError = nil } })
    }

    private var importErrorMessage: LocalizedStringKey {
        switch importError {
        case .notMasenseExport?: "import.error.notMasense"
        case .needsAppUpdate?: "import.error.needsUpdate"
        case .unreadable?, nil: "import.error.unreadable"
        }
    }

    private func deleteAll() {
        guard (try? ExportService.deleteAll(context: context)) != nil else { return }
        Task {
            await services.notifications.replaceAll(with: [])
            restartOnboarding()
        }
    }

    // MARK: 정보

    private var infoSection: some View {
        Section {
            // D22: 버전과 빌드 번호를 함께 ("0.2 (5)"). 피드백에서 어느 빌드인지 가리키기 쉽게
            LabeledContent("settings.info.version") {
                Text(verbatim: AppConfig.appVersionWithBuild)
            }
            if let url = AppConfig.privacyPolicyURL {
                Link("settings.info.privacy", destination: url)
            }
            // D40 오픈 베타: 의견은 TestFlight 스크린샷 피드백 또는 메일
            Button("settings.info.feedback", action: sendFeedback)
            Button("settings.info.roleNotice") { sheet = .roleNotice }
            // 출처 있는 일반 정보 카드 (D9)
            NavigationLink("info.title") { InfoListView() }
            LabeledContent("settings.info.openSource") {
                Text("settings.info.none")
            }
        } header: {
            SectionHeaderText("settings.section.info")
        } footer: {
            // TestFlight 빌드에서만. App Store 빌드에는 TestFlight 피드백 안내를 띄우지 않는다
            if AppConfig.isOpenBeta, AppConfig.isTestFlightBuild {
                Text("settings.info.openBeta \(AppConfig.buildNumber)")
            }
        }
        .frostRow()
    }

    /// D41 설정 맨 아래 관리자 표시 (2026-11-03 사람 요청 "관리자 Hanpark 및 달 마크"). 달은 SF Symbol
    private var creditSection: some View {
        Section {
            HStack(spacing: Spacing.s2) {
                Image(systemName: "moon.stars.fill")
                    .foregroundStyle(Color.accent)
                    .accessibilityHidden(true)
                Text("settings.credit \(AppConfig.adminName)")
                    .font(Typography.caption)
                    .foregroundStyle(Color.inkSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .center)
            .padding(.vertical, Spacing.s2)
            .listRowBackground(Color.clear)
            .accessibilityElement(children: .combine)
        }
    }
}

/// 역할 고지 다시 보기
private struct RoleNoticeSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.s4) {
                    Text("onboarding.role.title")
                        .font(.largeTitle.weight(.bold))
                    Text("role.notice")
                    Text("age.notice")
                    Text("data.local")
                }
                .font(Typography.body)
                .lineSpacing(Typography.bodyLineSpacing)
                .foregroundStyle(Color.ink)
                .padding(.horizontal, Spacing.screenHorizontal)
                .padding(.vertical, Spacing.s5)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .background(Color.midnightElevated)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("onboarding.role.accept") { dismiss() }
                }
            }
        }
        .presentationBackground(Color.midnightElevated)
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
    .modelContainer(ModelContainer.preview)
    .preferredColorScheme(.dark)
}
