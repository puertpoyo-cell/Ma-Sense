import SwiftData
import SwiftUI

/// 워치 첫 화면: 다음 투약 한눈에 + 투약 기록 + 마선생에게 묻기
struct WatchRootView: View {
    @Query(filter: #Predicate<Prescription> { $0.isActive }) private var active: [Prescription]
    @Query private var allDoses: [Dose]
    @Query private var checks: [ConditionCheck]
    @Environment(\.calendar) private var calendar
    @State private var router = WatchRouter.shared

    var body: some View {
        NavigationStack {
            TimelineView(.everyMinute) { timeline in
                List {
                    if let prescription = active.first {
                        WatchNextDoseCard(prescription: prescription, allDoses: allDoses.map(\.snapshot), now: timeline.date)
                        NavigationLink {
                            WatchDoseLogView(prescription: prescription)
                        } label: {
                            Label("action.logDose", systemImage: "plus.circle.fill")
                        }
                        // D51: 투약 후 24·48시간 창이 열려 있으면 컨디션 체크
                        if let open = openCondition(now: timeline.date) {
                            NavigationLink {
                                WatchConditionView(dose: open.dose, window: open.window)
                            } label: {
                                Label(LocalizedStringKey(open.window.titleKey), systemImage: "list.bullet.clipboard")
                            }
                        }
                    } else {
                        Text("watch.noPrescription")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    NavigationLink {
                        WatchCoachView()
                    } label: {
                        HStack(spacing: 8) {
                            WatchCoachFace(size: 28)
                            Text("watch.coach.ask")
                        }
                    }
                }
            }
            .navigationTitle("watch.title")
            // D51: 시계 화면 컴플리케이션 요약. 열 때와 기록이 바뀔 때
            .task(id: complicationKey) { publishComplication() }
            #if DEBUG
            .task { await router.applyScreenshotRoute() }
            #endif
            .navigationDestination(item: $router.destination) { destination in
                switch destination {
                case .doseLog:
                    if let prescription = active.first {
                        WatchDoseLogView(prescription: prescription)
                    }
                case .condition:
                    if let open = openCondition(now: .now) {
                        WatchConditionView(dose: open.dose, window: open.window)
                    }
                case .coach:
                    WatchCoachView()
                }
            }
        }
    }
}

extension WatchRootView {
    /// 기록 수와 처방이 바뀌면 달라지는 값 (iCloud로 들어온 기록 포함)
    fileprivate var complicationKey: String {
        "\(active.first?.id.uuidString ?? "-")-\(allDoses.count)-\(allDoses.filter(\.isCancelled).count)"
    }

    fileprivate func publishComplication() {
        let prescription = active.first
        WatchComplicationPublisher.publish(
            prescription: prescription?.snapshot,
            doses: prescription?.doseSnapshots ?? [],
            allDoses: allDoses.map(\.snapshot),
            now: .now,
            calendar: calendar
        )
    }

    /// 지금 열려 있는 컨디션 창 (R5). 24시간 창이 먼저
    fileprivate func openCondition(now: Date) -> (dose: Dose, window: ConditionWindow)? {
        let open = ConditionRules.openConditionWindows(doses: allDoses.map(\.snapshot), checks: checks.compactMap(\.snapshot), now: now)
        guard let first = open.first, let dose = allDoses.first(where: { $0.id == first.dose.id }) else { return nil }
        return (dose, first.window)
    }
}

/// 다음 투약 카드: "D-3 · 목 오후 8:00" / "오늘" / "예정일이 지났습니다" / "이번 주 기록 완료". 지난 부위
struct WatchNextDoseCard: View {
    let prescription: Prescription
    let allDoses: [DoseSnapshot]
    let now: Date
    @Environment(\.calendar) private var calendar

    var body: some View {
        let p = prescription.snapshot
        let doses = prescription.doseSnapshots
        let cycles = CycleRules.cycles(for: p, doses: doses, now: now, until: now.addingTimeInterval(28 * 86_400), calendar: calendar)
        VStack(alignment: .leading, spacing: 4) {
            Text("watch.nextDose")
                .font(.caption2)
                .foregroundStyle(.secondary)
            switch CycleRules.nextDose(cycles: cycles, doses: doses, now: now, pauses: p.pauses) {
            case let .due(cycle, _)?:
                let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: cycle.scheduledDate)).day ?? 0
                Text(days == 0 ? String(localized: "watch.today") : String(format: L10n.string("watch.dMinus %lld"), days))
                    .font(.title2.weight(.semibold))
                Text(verbatim: cycle.scheduledDate.formatted(.dateTime.weekday(.abbreviated).hour().minute()))
                    .font(.footnote)
            case .overdue?:
                Text("watch.overdue")
                    .font(.headline)
            case let .done(_, next)?:
                Text("watch.done")
                    .font(.headline)
                if let next {
                    Text(verbatim: next.scheduledDate.formatted(.dateTime.month(.defaultDigits).day().weekday(.abbreviated)))
                        .font(.footnote)
                }
            case let .paused(pause)?:
                // R29 쉬는 중: 다음 예정을 보이지 않는다
                Text(LocalizedStringKey(pause.endsTreatment ? "watch.treatmentEnded" : "watch.paused"))
                    .font(.headline)
            case nil:
                Text("watch.exhausted")
                    .font(.headline)
            }
            if let last = SiteRules.siteHistory(doses: allDoses).first {
                Text(String(format: L10n.string("watch.lastSite %@"), last.site.localizedName))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            Text(String(format: L10n.string("watch.remaining %lld"), PrescriptionRules.remainingDoses(p: p, doses: doses)))
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }
}
