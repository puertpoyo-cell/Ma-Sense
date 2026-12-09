import Foundation

/// B3 평가 요청의 기기 저장 (UserDefaults, 스키마·iCloud와 무관). 판단은 `ReviewPromptRules`
enum ReviewPromptService {
    private static let firstExportKey = "review.firstReportExportAt"
    private static let requestedKey = "review.requested"

    /// 리포트 내보내기(공유)를 누를 때. 처음 한 번만 남긴다
    static func noteReportExported(now: Date = Date(), defaults: UserDefaults = .standard) {
        guard defaults.object(forKey: firstExportKey) == nil else { return }
        defaults.set(now, forKey: firstExportKey)
    }

    /// 지금 물어도 되면 true를 돌려주고 "물었음"으로 남긴다 (두 번 묻지 않게 먼저 남긴다)
    static func consumeIfDue(now: Date = Date(), calendar: Calendar = .current, defaults: UserDefaults = .standard) -> Bool {
        let due = ReviewPromptRules.shouldRequest(
            firstExportAt: defaults.object(forKey: firstExportKey) as? Date,
            alreadyRequested: defaults.bool(forKey: requestedKey),
            now: now,
            calendar: calendar
        )
        if due { defaults.set(true, forKey: requestedKey) }
        return due
    }
}
