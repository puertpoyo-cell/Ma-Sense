import Foundation

/// 런타임에 만든 키로 `Localizable.xcstrings` 문자열을 찾는다.
/// `String(localized: "site.\(x)")`처럼 보간 리터럴을 쓰면 키가 "site.%@"로 바뀌어 찾지 못하므로 이 함수를 거친다.
enum L10n {
    static func string(_ key: String) -> String {
        String(localized: String.LocalizationValue(key))
    }

    /// D53 리포트 영어판: 지정한 언어 묶음에서 찾는다. nil이면 기기 언어
    static func string(_ key: String, bundle: Bundle?) -> String {
        guard let bundle else { return string(key) }
        return String(localized: String.LocalizationValue(key), bundle: bundle)
    }
}

/// D53 리포트를 영어로 (해외 진료·영문 기록용). 리포트 화면의 스위치, 기기 설정
enum ReportLanguage {
    static let key = "report.english"
    static let englishLocale = Locale(identifier: "en_US")

    /// 앱 안의 영어 문구 묶음
    static let englishBundle: Bundle? = Bundle.main.path(forResource: "en", ofType: "lproj").flatMap { Bundle(path: $0) }
}
