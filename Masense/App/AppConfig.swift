import Foundation

/// 출시 전에 사람이 정하는 값들. 정해지기 전에는 관련 UI를 숨긴다.
enum AppConfig {
    /// 개인정보 처리방침 URL (COMPLIANCE.md 5). 원문 docs/privacy/index.html을 Vercel에 게시 (2026-10-22, 시행 2026-10-30)
    /// nil이면 설정 > 정보에 항목을 보이지 않는다
    static let privacyPolicyURL: URL? = URL(string: "https://masense-privacy.vercel.app/")

    /// D40 오픈 베타 의견 이메일 (처리방침 10과 같은 주소). 설정 > 정보 "의견 보내기"
    static let feedbackEmail = "puertpoyo@gmail.com"

    /// 설정 > 정보 "의견 보내기" 메일 주소. 제목에 버전·빌드, 본문 아래에 기기·OS·환경을 미리 채운다 (어느 빌드·기기인지 묻지 않게).
    /// B4: `details`는 기기 모델 식별자·언어·글자 크기·iCloud 상태 같은 환경 정보만. 건강 기록은 절대 넣지 않는다
    static func feedbackMailURL(device: String, systemVersion: String, details: [String] = []) -> URL? {
        var components = URLComponents()
        components.scheme = "mailto"
        components.path = feedbackEmail
        let footer = (["\(device) · iOS \(systemVersion) · 마선생 \(appVersionWithBuild)"] + details).joined(separator: "\n")
        components.queryItems = [
            URLQueryItem(name: "subject", value: "마선생 의견 \(appVersionWithBuild)"),
            URLQueryItem(name: "body", value: "\n\n---\n\(footer)"),
        ]
        return components.url
    }

    /// 단백질 권고 범위(1.2~1.6 g/kg) 출처 문구의 `Localizable` 키 (COMPLIANCE.md 2.2: 출처 명시가 허용 조건).
    /// nil이면 설정의 권고 범위 안내를 보이지 않는다. 목표 입력과 기록은 출처와 무관하게 동작한다.
    /// 2026-10-22 결정: 표시. 출처는 2025 미국 4개 학회 공동 권고문 (감량 중 1.2~1.6 g/kg/일, 지속 2 g/kg/일 초과는 피함)
    static let proteinGuideSource: String? = "protein.source"

    /// 감량 속도 일반 권장 범위(주 0.5~1 kg) 출처 문구의 `Localizable` 키 (COMPLIANCE.md 2.2).
    /// nil이면 체중 카드의 감량 속도 안내(R8)를 보이지 않는다. 2026-10-22 결정: CDC 기준으로 표시
    static let paceGuideSource: String? = "pace.source"

    // MARK: 번들 정보

    /// "1.0.0". 리포트 바닥글
    static var appVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
    }

    /// "5" (CURRENT_PROJECT_VERSION). 설정 > 정보, TestFlight 피드백에서 빌드를 가리킬 때
    static var buildNumber: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1"
    }

    /// "0.2 (5)". 설정 > 정보 (D22, 2026-10-28 사람 요청 "빌드 번호 텍스트")
    static var appVersionWithBuild: String {
        "\(appVersion) (\(buildNumber))"
    }

    /// 오픈 베타 동안 설정 > 정보에 안내 한 줄 (D22). 정식 출시 때 false로
    static let isOpenBeta = false

    /// D56 (2026-12-14 사람 결정): 1.0은 리포트 PDF 내보내기·테마를 구매 없이 연다. 인앱 상품은 1.0에 등록하지 않는다.
    /// 유료는 1.1에서 (그때 false로 바꾸고 상품을 등록한다)
    static let isLaunchFree = true

    /// D55: TestFlight로 받은 빌드인지 (영수증 이름이 sandboxReceipt). App Store 빌드에서 "TestFlight 피드백으로 보내 주세요"
    /// 안내가 보이지 않게 한다. Xcode로 직접 설치한 빌드는 영수증이 없어 false
    static var isTestFlightBuild: Bool {
        Bundle.main.appStoreReceiptURL?.lastPathComponent == "sandboxReceipt"
    }

    /// D48 (2026-11-09 사람 결정 "오픈 베타에는 무료"): 오픈 베타 동안은 리포트 PDF 내보내기·테마를 구매 없이 연다.
    /// 구매 기록(`hasPurchasedPro`)은 그대로 두고 화면에서만 연다. D56: 1.0은 `isLaunchFree`로 계속 연다
    static func isProUnlocked(hasPurchased: Bool) -> Bool {
        hasPurchased || isOpenBeta || isLaunchFree
    }

    /// D41 설정 맨 아래 관리자 이름
    static let adminName = "Hanpark"

    /// N-I1 (v2 준비): 개인 iCloud 동기화. **사람이 Xcode에서 iCloud(CloudKit) Capability와 컨테이너
    /// `iCloud.com.puertpoyo.masense`, Background Modes(Remote notifications)를 켠 뒤에만** true로 바꾼다 (TESTFLIGHT.md 7).
    /// Capability 없이 true면 앱이 시작할 때 컨테이너를 못 열어 죽는다. 켤 때 처리방침 2장·3장을 "iCloud에 백업됩니다"로 고친다
    /// D26 (2026-11-01 사람 결정 "폰 여러 대 사용 시 상호 업데이트, iCloud 활용"): 켬
    static let iCloudSyncEnabled = true

    /// 이 실행에서 실제로 iCloud에 붙는지. 서명 없이 도는 실행은 iCloud 권한이 없어 붙으면 시작하다 멈출 수 있으므로 늘 기기 안에만:
    /// 단위 테스트(CI는 서명 없이 시뮬레이터), 시뮬레이터, DEBUG 스크린샷·예시 데이터 실행(예시가 개인 iCloud로 올라가지 않게)
    /// D26-1 (빌드 30 실행 안 됨, 2026-11-01): iCloud로 저장소를 열지 못하면 기기 안 저장소로 열고 이유를 남긴다.
    /// 이번 실행에서 iCloud에 실제로 붙었는지 (`ModelContainer.masense`가 정한다)
    static var cloudSyncActive: Bool {
        get { UserDefaults.standard.bool(forKey: "cloudSync.active") }
        set { UserDefaults.standard.set(newValue, forKey: "cloudSync.active") }
    }

    /// iCloud로 열지 못한 이유 (설정 > 데이터에 보인다). 붙으면 지운다
    static var cloudSyncFailure: String? {
        get { UserDefaults.standard.string(forKey: "cloudSync.failure") }
        set { UserDefaults.standard.set(newValue, forKey: "cloudSync.failure") }
    }

    /// D32 (2026-11-01 사람 결정): 투약일 Live Activity(잠금 화면·다이내믹 아일랜드 실시간 현황)를 띄우지 않는다. 투약 알림만.
    /// 코드는 남겨 두고 이 값으로 끈다
    static let doseDayLiveActivityEnabled = false

    /// iCloud 컨테이너 (entitlements와 같아야 한다)
    static let cloudKitContainer = "iCloud.com.puertpoyo.masense"

    static var usesCloudSync: Bool {
        guard iCloudSyncEnabled else { return false }
        #if targetEnvironment(simulator)
        return false
        #else
        let process = ProcessInfo.processInfo
        if process.environment["XCTestConfigurationFilePath"] != nil { return false }
        #if DEBUG && !os(watchOS)
        // ScreenshotRoute는 iOS 앱에만 있다 (워치 Debug 빌드가 깨지지 않게)
        if ScreenshotRoute.current != nil || process.arguments.contains("-seedSampleData") { return false }
        #endif
        return true
        #endif
    }
}
