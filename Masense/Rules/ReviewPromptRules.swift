import Foundation

/// R33. App Store 평가 요청 (B3, 역제안 2026-12-08 "리포트를 처음 내보낸 다음 날 앱을 열 때 한 번").
/// 진료에 리포트를 한 번 써 본 뒤에만 묻는다. 기록 직후·체중 화면에서는 묻지 않고, 한 번 물었으면 다시 묻지 않는다.
/// 보상·연속 기록과 엮지 않는다 (COMPLIANCE 2.1-4)
enum ReviewPromptRules {
    /// 첫 내보내기가 있었고, 그날이 지났고(달력 날짜 기준), 아직 묻지 않았으면 true
    static func shouldRequest(firstExportAt: Date?, alreadyRequested: Bool, now: Date, calendar: Calendar) -> Bool {
        guard !alreadyRequested, let firstExportAt else { return false }
        return calendar.startOfDay(for: now) > calendar.startOfDay(for: firstExportAt)
    }
}
