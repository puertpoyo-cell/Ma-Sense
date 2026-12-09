import SwiftData
import SwiftUI

/// S5 리포트. 기간 선택 → A4 미리보기 → PDF 내보내기(구매 시 공유, 미구매 시 구매 시트).
struct ReportView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.calendar) private var calendar
    @Environment(\.services) private var services
    @Query(sort: \Prescription.startDate) private var prescriptions: [Prescription]
    @Query(sort: \ConditionCheck.checkedAt) private var checks: [ConditionCheck]
    @Query(sort: \WeightSample.measuredAt) private var weights: [WeightSample]
    @Query private var settingsList: [UserSettings]
    @Query(sort: \ProteinEntry.date) private var proteins: [ProteinEntry]
    @Query(sort: \StrengthSession.startedAt) private var sessions: [StrengthSession]
    @Query(sort: \ClinicQuestion.createdAt) private var questions: [ClinicQuestion]
    @Query(sort: \LabResult.measuredAt) private var labResults: [LabResult]

    @State private var period: ReportPeriod?
    @State private var showsQuestions = false
    @State private var pdfURL: URL?
    /// D53 리포트를 영어로
    @AppStorage(ReportLanguage.key) private var english = false
    @State private var showsPurchase = false
    @State private var overflows = false
    /// 펼침 배치용 스크롤 화면 크기 (D23)
    @State private var viewport: CGSize = .zero
    /// D46 (U1 A4) 미리보기 크게 보기
    @State private var zoomedReport: ClinicReport?
    /// D37 건강 앱 잠 (최근 1년, 열 때 읽음)
    @State private var sleepNights: [SleepNight] = []

    private var activePrescription: Prescription? { prescriptions.first { $0.isActive } }
    private var settings: UserSettings? { settingsList.first }
    private var isPurchased: Bool { AppConfig.isProUnlocked(hasPurchased: settings?.hasPurchasedPro ?? false) }
    private var accent: Color { ReportPage.accent(forTheme: settings?.reportTheme ?? "midnight") }

    /// 이번에 고른 기간, 없으면 설정에 저장한 기본 기간, 없으면 R12 기본값
    private var selectedPeriod: ReportPeriod {
        period ?? ReportBuilder.defaultPeriod(
            saved: settings?.reportDefaultPeriod.flatMap(ReportPeriod.init(storageValue:)),
            hasActivePrescription: activePrescription != nil,
            hasNextClinicDate: activePrescription?.nextClinicDate != nil
        )
    }

    var body: some View {
        content
            .task {
                let since = calendar.date(byAdding: .year, value: -1, to: .now) ?? .now
                let segments = (try? await services.healthKit.sleepSegments(since: since)) ?? []
                sleepNights = SleepRules.nights(from: segments, calendar: calendar)
            }
    }

    private var content: some View {
        TimelineView(.everyMinute) { timeline in
            ScrollView {
                // D23: 펼친 가로 화면은 왼쪽 물어볼 것·기간·내보내기, 오른쪽 A4 미리보기 2단. 접힌 폭은 한 단
                UnfoldLayout(container: viewport) { shown in
                    let columns = UnfoldRules.columns(for: shown)
                    VStack(alignment: .leading, spacing: Spacing.cardGap) {
                        if prescriptions.isEmpty {
                            Text("report.empty")
                                .font(Typography.body)
                                .foregroundStyle(Color.inkSecondary)
                        } else {
                            let report = makeReport(now: timeline.date)
                            if columns == 2 {
                                HStack(alignment: .top, spacing: Spacing.cardGap) {
                                    VStack(alignment: .leading, spacing: Spacing.cardGap) {
                                        questionsCard
                                        periodPicker
                                        languageToggle
                                        if overflows {
                                            NoticeLine("report.overflow")
                                        }
                                        export(report)
                                    }
                                    .frame(maxWidth: .infinity, alignment: .topLeading)
                                    preview(report)
                                        .frame(maxWidth: .infinity, alignment: .topLeading)
                                }
                            } else {
                                questionsCard
                                periodPicker
                                languageToggle
                                preview(report)
                                if overflows {
                                    NoticeLine("report.overflow")
                                }
                                export(report)
                            }
                        }
                        NoticeLine("report.disclaimer")
                    }
                    .padding(.horizontal, Spacing.screenHorizontal)
                    .padding(.vertical, Spacing.s4)
                    .padding(.bottom, Spacing.s6)
                }
            }
            .tabBarClearance()
            .readsViewportSize(into: $viewport)
        }
        .midnightBackground()
        .navigationTitle("tab.report")
        .recordsSegmentBar()
        .sheet(isPresented: $showsPurchase) {
            if let settings {
                ReportPurchaseSheet(settings: settings)
            }
        }
        .sheet(isPresented: $showsQuestions) {
            ClinicQuestionsSheet()
        }
    }

    // MARK: 진료 때 물어볼 것 (D6, R15)

    /// 아직 묻지 않은 것 앞 3개와 나머지 수. 적은 내용은 리포트 G 위에 실린다
    private var questionsCard: some View {
        let pending = ClinicQuestionRules.pending(questions.map(\.snapshot))
        return FrostCard {
            VStack(alignment: .leading, spacing: Spacing.s3) {
                Text("clinic.questions.title")
                    .font(Typography.sectionHeader)
                    .foregroundStyle(Color.ink)
                if pending.isEmpty {
                    Text("clinic.questions.empty")
                        .font(Typography.body)
                        .foregroundStyle(Color.inkSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    VStack(alignment: .leading, spacing: Spacing.s2) {
                        ForEach(pending.prefix(3)) { question in
                            HStack(alignment: .firstTextBaseline, spacing: Spacing.s2) {
                                Image(systemName: "circle")
                                    .font(Typography.caption)
                                    .foregroundStyle(Color.inkSecondary)
                                    .accessibilityHidden(true)
                                Text(verbatim: question.text)
                                    .font(Typography.body)
                                    .foregroundStyle(Color.ink)
                                    .lineLimit(2)
                            }
                        }
                        if pending.count > 3 {
                            Text("clinic.questions.more \(pending.count - 3)")
                                .font(Typography.caption)
                                .foregroundStyle(Color.inkSecondary)
                        }
                    }
                }
                AdaptiveStack(spacing: Spacing.s2) {
                    GhostButton("clinic.questions.manage") { showsQuestions = true }
                    // 증상 기록을 보고 물어볼 것으로 옮긴다 (D9)
                    NavigationLink("symptom.flow.open") { SymptomFlowView() }
                        .buttonStyle(.ghost)
                }
            }
        }
    }

    // MARK: 기간 (R12)

    private var periodPicker: some View {
        Picker("report.periodPicker", selection: Binding(get: { selectedPeriod }, set: { period = $0 })) {
            if activePrescription != nil {
                // D46 (U1 A3): 세그먼트에 다 들어가게 짧게, 화면 읽기는 전체 이름
                Text("report.period.sinceClinic.short")
                    .accessibilityLabel(Text("report.period.sinceClinic"))
                    .tag(ReportPeriod.sinceClinic)
            }
            ForEach(ReportPeriod.weekChoices, id: \.self) { weeks in
                Text("report.period.weeks \(weeks)").tag(ReportPeriod.weeks(weeks))
            }
        }
        .pickerStyle(.segmented)
    }

    /// D53 해외 진료·영문 기록용. 미리보기와 PDF가 함께 바뀐다
    private var languageToggle: some View {
        Toggle("report.english", isOn: $english)
            .font(Typography.label)
            .foregroundStyle(Color.ink)
            .tint(Color.accent)
    }

    // MARK: 미리보기·내보내기

    private func preview(_ report: ClinicReport) -> some View {
        Button { zoomedReport = report } label: {
            ReportPreviewView(report: report, accent: accent)
                .overlay(alignment: .bottomTrailing) {
                    Label("report.zoom.open", systemImage: "arrow.up.left.and.arrow.down.right")
                        .font(Typography.caption)
                        .foregroundStyle(Color.ink)
                        .padding(.horizontal, Spacing.s2)
                        .padding(.vertical, Spacing.s1)
                        .background(.ultraThinMaterial, in: Capsule())
                        .padding(Spacing.s2)
                }
        }
        .buttonStyle(.plain)
        .accessibilityHint(Text("report.zoom.hint"))
        .task(id: OverflowKey(report: report, english: english)) {
            overflows = !ReportRenderer.fitsOnePage(report, calendar: calendar)
            #if DEBUG
            exportSampleReportIfAsked(report)
            #endif
        }
        .fullScreenCover(item: Binding(
            get: { zoomedReport.map(ZoomedReport.init) },
            set: { zoomedReport = $0?.report }
        )) { item in
            ReportZoomView(report: item.report, accent: accent)
        }
    }

    /// 넘침은 언어가 바뀌어도 다시 잰다 (영어 문구는 길이가 다르다)
    private struct OverflowKey: Equatable {
        let report: ClinicReport
        let english: Bool
    }

    private struct ZoomedReport: Identifiable {
        let report: ClinicReport
        var id: Date { report.generatedAt }
    }

    private func export(_ report: ClinicReport) -> some View {
        exportControls
            .task(id: ExportKey(report: report, isPurchased: isPurchased, english: english)) {
                await renderIfPurchased(report)
            }
    }

    @ViewBuilder
    private var exportControls: some View {
        if isPurchased {
            if let pdfURL {
                ShareLink(item: pdfURL, preview: SharePreview(pdfURL.lastPathComponent)) {
                    Text("report.export")
                }
                .buttonStyle(.primary)
                // B3: 첫 내보내기를 남겨 다음 날 한 번 평가를 묻는다 (R33)
                .simultaneousGesture(TapGesture().onEnded { ReviewPromptService.noteReportExported() })
            } else {
                PrimaryButton("report.export") {}
                    .disabled(true)
                    .opacity(0.4)
            }
        } else {
            PrimaryButton("report.export") { showsPurchase = true }
        }
    }

    private struct ExportKey: Equatable {
        let report: ClinicReport
        let isPurchased: Bool
        let english: Bool
    }

    private func renderIfPurchased(_ report: ClinicReport) async {
        guard isPurchased else {
            pdfURL = nil
            return
        }
        pdfURL = try? ReportRenderer.writePDF(report: report, accent: accent, calendar: calendar)
    }

    #if DEBUG
    /// 마케팅 자료(의원 안내 키트)용: 실행 인자 `-exportSampleReport`를 주면 예시 데이터 리포트 PDF를
    /// 구매 여부와 상관없이 Documents/sample-report.pdf로 쓴다. CI `screenshots.yml`이 꺼내 로그에 남긴다 (docs/MARKETING.md)
    private func exportSampleReportIfAsked(_ report: ClinicReport) {
        guard ProcessInfo.processInfo.arguments.contains("-exportSampleReport"),
              let url = try? ReportRenderer.writePDF(report: report, accent: accent, calendar: calendar),
              let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else { return }
        let target = documents.appendingPathComponent("sample-report.pdf")
        try? FileManager.default.removeItem(at: target)
        try? FileManager.default.copyItem(at: url, to: target)
    }
    #endif

    private func makeReport(now: Date) -> ClinicReport {
        let interval = ReportBuilder.interval(
            for: selectedPeriod,
            activePrescriptionStart: activePrescription?.startDate,
            now: now,
            calendar: calendar
        )
        var report = ReportBuilder.build(
            period: interval,
            prescriptions: prescriptions.map {
                ReportBuilder.PrescriptionData(prescription: $0.snapshot, doses: $0.doseSnapshots, isActive: $0.isActive)
            },
            checks: checks.compactMap(\.snapshot),
            weights: HealthCache.shared.weights(adding: weights.map(\.snapshot)),
            proteins: proteins.map(\.snapshot),
            sessions: HealthCache.shared.sessions(adding: sessions.map(\.snapshot)),
            proteinTarget: settings?.proteinTargetGrams,
            heightCm: settings?.heightCm,
            questions: questions.map(\.snapshot),
            labs: labResults.map(\.snapshot),
            now: now,
            calendar: calendar,
            appVersion: AppConfig.appVersion
        )
        report.sleep = SleepRules.summary(SleepRules.nights(sleepNights, in: interval), calendar: calendar)
        return report
    }
}

#Preview {
    NavigationStack {
        ReportView()
    }
    .modelContainer(ModelContainer.previewWithSampleData)
    .preferredColorScheme(.dark)
}
