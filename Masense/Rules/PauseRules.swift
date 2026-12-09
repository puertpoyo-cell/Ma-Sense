import Foundation

/// R29. 치료 쉬는 중·끝냄 (D54, 2026-12-09 사람 결정). 판단하지 않고 사용자가 고른 구간만 따른다
enum PauseRules {
    /// `date`를 포함하는 쉬는 기간. 여럿이면 가장 늦게 시작한 것
    static func pause(covering date: Date, in pauses: [PauseSnapshot]) -> PauseSnapshot? {
        pauses.filter { $0.covers(date) }.max { $0.start < $1.start }
    }

    /// 지금 쉬는 중인 기간 (끝나지 않았고 이미 시작한 것)
    static func active(at now: Date, in pauses: [PauseSnapshot]) -> PauseSnapshot? {
        pauses.filter { $0.end == nil && $0.start <= now }.max { $0.start < $1.start }
    }
}
