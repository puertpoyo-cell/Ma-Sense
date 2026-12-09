import Foundation
import SwiftData

/// 치료 쉬는 중·끝냄 (D54, 2026-12-09 사람 결정 "쉬는 중 모드 1.0에 넣기", 역제안 C1).
/// 쉬는 동안(`startDate` ~ `endDate`) 투약 알림을 멈추고, 빠진 주를 누락으로 세지 않는다 (RULES.md R29).
/// 처방과 관계 없이 날짜 구간만 들고 있어 기존 모델을 바꾸지 않는다 (CloudKit 운영 스키마는 추가만).
/// 이 파일은 워치 타깃에도 들어간다 (Foundation·SwiftData만)
@Model
final class TreatmentPause {
    var id: UUID = UUID()
    /// 쉬기 시작한 시각
    var startDate: Date = Date.now
    /// 다시 시작한 시각. nil이면 지금 쉬는 중
    var endDate: Date?
    /// "치료 마침"으로 시작했으면 true. 동작은 쉬는 중과 같고 문구만 다르다
    var endsTreatment: Bool = false
    var createdAt: Date = Date.now

    init(
        id: UUID = UUID(),
        startDate: Date,
        endDate: Date? = nil,
        endsTreatment: Bool = false,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.startDate = startDate
        self.endDate = endDate
        self.endsTreatment = endsTreatment
        self.createdAt = createdAt
    }

    var snapshot: PauseSnapshot {
        PauseSnapshot(start: startDate, end: endDate, endsTreatment: endsTreatment)
    }
}

extension TreatmentPause {
    /// 저장소의 모든 쉬는 기간. 이 모델을 모르는 저장소(스키마에 없음)면 빈 배열
    static func all(in context: ModelContext) -> [TreatmentPause] {
        (try? context.fetch(FetchDescriptor<TreatmentPause>(sortBy: [SortDescriptor(\.startDate)]))) ?? []
    }

    /// 지금 쉬는 중인 기록 (끝나지 않은 것 중 가장 최근)
    static func active(in context: ModelContext, now: Date) -> TreatmentPause? {
        all(in: context).last { $0.startDate <= now && $0.endDate == nil }
    }

    /// 쉬기 시작. 이미 쉬는 중이면 그 기록의 종류만 바꾼다
    static func start(in context: ModelContext, now: Date, endsTreatment: Bool) {
        if let current = active(in: context, now: now) {
            current.endsTreatment = endsTreatment
        } else {
            context.insert(TreatmentPause(startDate: now, endsTreatment: endsTreatment))
        }
        try? context.save()
    }

    /// 다시 시작. 끝나지 않은 쉬는 기록을 모두 지금으로 닫는다 (다른 기기에서 겹쳐 만든 것까지)
    static func resume(in context: ModelContext, now: Date) {
        for pause in all(in: context) where pause.endDate == nil {
            pause.endDate = max(now, pause.startDate)
        }
        try? context.save()
    }
}
