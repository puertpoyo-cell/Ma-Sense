# MILESTONES — 빌드 순서

Claude Code는 매 세션 이 파일에서 현재 위치를 확인하고, 완료한 항목의 체크박스를 갱신합니다. 한 마일스톤 안에서는 위에서 아래 순서로 진행합니다.

## M0 — 뼈대 (0.5주)

완료 기준: 빈 앱이 빌드·실행되고, 테스트 타깃이 돌고, 디자인 토큰이 보인다.

- [x] Xcode 프로젝트 `Masense` 생성 (iOS 17, SwiftUI, SwiftData 체크 해제 후 수동 구성)
- [x] `CLAUDE.md` 폴더 구조대로 그룹 생성
- [x] `DesignSystem/` 토큰 (`Color+Tokens`, `Spacing`, `Typography`), `FrostCard`, `PrimaryButton`, `RecordedToast`
- [x] `App/MasenseApp.swift` — `ModelContainer` 구성 (SchemaV1), 다크 고정
- [x] `Localizable.xcstrings` 생성, `COMPLIANCE.md` 3.2 고정 문구 등록
- [x] `MasenseTests` 타깃, 더미 테스트 1개 통과
- [x] 탭 3개 빈 화면 + 설정 push
- [x] GitHub Actions CI (`.github/workflows/ci.yml`, macOS 러너 `xcodebuild test`)

## M1 — 투약 루프 MVP (2~3주)

완료 기준: 온보딩 → 투약 기록 → 컨디션 체크 → 리포트 PDF까지 한 바퀴가 돈다. TestFlight 1차.

### M1-a 모델·규칙
- [x] `Models/` SchemaV1 5개 모델 (`DATA_MODEL.md`)
- [x] `Rules/CycleRules.swift` R1·R2·R3 + 테스트 (`Rules/Snapshots.swift`, `Models/Snapshots+Models.swift` 포함)
- [x] `Rules/NotificationRules.swift` R4 + 테스트
- [x] `Rules/ConditionRules.swift` R5 + 테스트
- [x] `Rules/SiteRules.swift` R6 + 테스트
- [x] `Rules/WeightRules.swift` R7 + 테스트
- [x] `Rules/PrescriptionRules.swift` R13 + 테스트

### M1-b 서비스
- [x] `NotificationService` — 권한, 4주 재등록, Dose 기록 시 취소 (`NotificationCoordinator`가 저장 데이터 → R4 → 등록)
- [x] `HealthKitService` — 권한, `bodyMass` 읽기, 캐시 upsert (`WeightSyncService`, 프로토콜 + Fake)
- [x] `StoreService` — StoreKit 2 비소모성 1종, 복원 (프로토콜 + Fake)
- [x] HealthKit capability(entitlement) + `NSHealthShareUsageDescription` 추가 — 2026-10-22 사용 결정, D3-a
- [x] StoreKit 상품 ID 확정 — `com.masense.pro` 유지 (2026-10-22 사람 결정)
- [ ] 로컬 구매 테스트용 `.storekit` 구성 파일 — App Store Connect에 상품을 만든 뒤 Xcode에서 "Sync this file with an app in App Store Connect"로 생성 (가격·이름이 ASC 값을 따른다). 스킴 Run > Options > StoreKit Configuration에 지정 — 사람
- [x] 번들 ID 확정 — `com.masense.app` (테스트 `com.masense.app.tests`), 2026-10-22 사람 결정
- [x] 서명 팀 선택 — Xcode Signing & Capabilities (2026-10-22 사람 지정, `DEVELOPMENT_TEAM`)
- [x] `Rules/ExportCodec.swift` + `ExportService` — 내보내기·가져오기 (`EXPORT_FORMAT.md`), round-trip 테스트 + fixture (main E, D4-E1)
- [x] Info.plist `UTExportedTypeDeclarations` (`.masense.json`) — `Config/Masense-Info.plist` (main E, D4-E2)

### M1-c 화면
- [x] S0 온보딩 4페이지 (HealthKit 버튼은 Info.plist 키 추가 전까지 숨김)
- [x] S9 PrescriptionSheet (`PrescriptionFormModel` + 테스트, 홈 빈 상태에서 열기)
- [x] `AppServices` DI (live/fake), 포그라운드 진입 시 알림 재등록
- [x] S1 TodayView: 1-1 카운트다운, 1-2 컨디션, 1-3 체중, 1-5 진료 (`TodayModel` + 테스트, `WeekSparkline`)
- [x] S2 DoseLogSheet + `BodyMapView` (`DoseLogModel` + 테스트)
- [x] S3 ConditionCheckSheet (`ConditionCheckModel` + 테스트, `SymptomChip`)
- [x] S4 HistoryView 투약·컨디션·체중 (`HistoryModel` + 테스트, 누락 행에서 과거 기록, 지난 컨디션 체크, `WeekChart`)
- [x] S6 SettingsView 처방·알림·연동·구매·데이터·정보 (`DataExportService` + 테스트). 리포트 섹션(테마·기본 기간)은 M1-d에서
- [x] WeightEntrySheet (`WeightEntryModel` + 테스트)

### M1-d 리포트
- [x] `Rules/ReportBuilder.swift` — `ClinicReport` 생성, 섹션 A~E·G·H + 테스트 (R12 기간 포함, 스냅샷 대신 값 비교)
- [x] `ReportView` 미리보기 (SwiftUI, 라이트 강제) — `ReportPage`(A4 고정 크기) + `ReportPreviewView`(폭 맞춤 축소)
- [x] `ReportRenderer` — `ImageRenderer` → PDF, `ShareLink` (PDFKit으로 A4 1장 검증)
- [x] 구매 게이트 (`ReportPurchaseSheet`)
- [x] 리포트 기본 기간을 설정에 저장 — 2026-10-22 결정, D3-b (SchemaV3)
- [ ] 실기기에서 12주·증상 10개·메모 5줄 리포트가 A4 한 장에 들어가는지 육안 확인 (높이 계산은 D2-a 테스트로 확인, 넘침 안내는 D2-a)

### M1-e 마감
- [x] 접근성 점검 — 코드 수준 (VoiceOver 레이블·토글 특성, AX 크기에서 가로→세로 `AdaptiveStack`, 온보딩 스크롤+버튼 고정)
- [ ] 접근성 실기기 확인 (VoiceOver 한 바퀴, 설정 > 손쉬운 사용 > 더 큰 텍스트 최대) — 사람
- [x] `COMPLIANCE.md` 2.1 금지선 전수 확인 — `scripts/compliance_check.py` + CI job, 기록은 COMPLIANCE.md 8
- [x] 개인정보 처리방침 초안 (`docs/PRIVACY.md`, 게시용 `docs/privacy/index.html`)
- [x] 처리방침 게시·URL 입력 (`AppConfig.privacyPolicyURL` = https://masense-privacy.vercel.app/), 시행일 2026-10-30·문의 이메일 (2026-10-22)
- [x] 베타 안내문·빌드 절차 (`docs/TESTFLIGHT.md`, 역할·연령 고지 포함)
- [ ] TestFlight 빌드 업로드 (번들 ID·서명·IAP 상품·HealthKit 결정 후) — 사람

## M2 — 근육 지키는 감량 (2주)

완료 기준: 단백질·운동 기록이 홈과 리포트에 반영된다. TestFlight 2차.

### M2-a 모델·규칙
- [x] SchemaV2 + `SchemaMigrationPlan` (V1 → V2 경량) — 디스크 저장소 마이그레이션 테스트 포함
- [x] `ProteinEntry`, `StrengthSession`, `HabitCheck` (내보내기·전체 삭제에도 포함)
- [x] `Rules/ProteinRules.swift` R9·R10 + 테스트
- [x] `Rules/StrengthRules.swift` R11 + 테스트
- [x] `Rules/PaceRules.swift` R8 + 테스트
- [x] `isLowConditionDay` 공용 함수 (`ConditionRules`)

### M2-b 화면
- [x] S1 1-4 오늘의 마디 카드 (끼니 4칸 `MealSlotRow`, 단백질 상태, 이번 주 운동 사실, 수분·식이섬유·수면 체크)
- [x] S7 ProteinSheet (식욕 저하일 모드 포함, `ProteinLogModel` + 테스트)
- [x] S8 StrengthSheet (저컨디션 순서, 예시 루틴 접힘, `StrengthLogModel` + 테스트)
- [ ] 예시 루틴 문구(`exercise.routine.*`) 검토 — 일반 건강관리 정보 범위인지 사람 확인 (COMPLIANCE.md 2.2)
- [x] S4 습관 세그먼트 캘린더 (`HistoryModel.habitMonth` + 테스트, 모양으로 구분)
- [x] S6 단백질 설정 섹션 (목표는 직접 입력, 앱이 기본값 제안 안 함)
- [x] 1-3 체중 카드에 `paceNotice`
- [x] 감량 속도 안내 출처 `AppConfig.paceGuideSource = "pace.source"` (CDC, 2026-10-22, D3-c)
- [x] 단백질 권고 범위 출처 `AppConfig.proteinGuideSource = "protein.source"` (2025 공동 권고문, D3-d)

### M2-c 리포트·연동
- [x] `ReportBuilder` F 섹션 (단백질 채운 날/기록·평균, 근력운동 횟수, 제지방량 시작→현재, 데이터 없으면 생략) + 테스트
- [x] `HealthKitService` `leanBodyMass` 읽기 (같은 날 HealthKit 체중 샘플에 붙임) + 테스트
- [x] (P2) HealthKit workout → StrengthSession 자동 인식 (`WorkoutSyncService`, upsert·삭제 반영) + 테스트
- [x] 리포트 테마 3종 (`accent` 교체, 설정에서 구매 후 선택)

### M2-d 마감
- [x] 금지선 재확인 (판단어 grep: 좋음, 부족, 충분, 성공, 달성) — `scripts/compliance_check.py`, 기록은 COMPLIANCE.md 8
- [ ] TestFlight 2차 — 사람

## D1 — 디자인 시스템 Blueprint Edition 적용 (2026-10-21)

> 실기기·시뮬레이터 육안 확인(도면 셀 정렬, 교차점 마커 위치, 큰 글자)은 사람 확인 대기 표 10번에 포함

완료 기준: DESIGN_SYSTEM.md(Blueprint Edition)의 토큰·컴포넌트가 기존 화면에 반영되고 기존 테스트가 그대로 통과한다.

- [x] DESIGN_SYSTEM.md 교체·정리 (초안과 코드 차이는 8절), SCREENS 1-1·RULES R6·R10·R11 동기화
- [x] 토큰: `frostHighlightTop/Bottom`, `gridHairline`, `gridCrosshair`, `paper*`, `siteRecent` 1.0/0.45/0.35/0.25, `metricLarge`, `sectionHeader`
- [x] `FrostCard` 하이라이트 그라데이션 보더 + 등장 모션, `BlueprintDivider`·`BlueprintCell`·`BlueprintSplit`, `DimensionValue`
- [x] `CountdownHero` 하이브리드 (24시간 기준 D-n / D-Day + 시간·분, D+n, 우측 예정 시간·회차 셀)
- [x] 홈 카드 도면 셀화 (체중, 오늘의 마디)
- [x] `BodyMapView` 직전 1회 강조 + "① 마지막 / ② 이전" 이력 행
- [x] `SymptomChip` 0|1|2|3 세그먼트 트랙, 심각도 3 볼드 + 하이라이트 테두리
- [x] R10 `isLowAppetiteDay` / R11 `isLowConditionDay` 분리
- [x] 시트 detent·그래버, `RecordedToast` 햅틱, 스파크라인 눈금 4pt, `MealSlotRow` 8pt, `WeekChart` y축 최소·최대
- [x] 리포트 라이트 토큰(`paper*`), 금지 아이콘 점검(`pills`, `scalemass`, `exclamationmark.triangle`) 추가

## D2 — 남은 사양 공백과 Blueprint 확장 (2026-10-22)

완료 기준: 사양에 있으나 비어 있던 동작을 채우고, 홈 밖 화면(기록 탭·설정·시트)도 DESIGN_SYSTEM.md 1·5.1을 따른다. 기존 테스트는 그대로 통과한다.

- [x] D2-a 리포트 넘침 안내 (REPORT_SPEC 형식): `ReportPage.Layout.measure`로 자연 높이를 재서 A4를 넘으면 미리보기 아래 `NoticeLine` "기간을 줄이면 한 장에 들어갑니다". D·E 줄은 60mm 이상, 부작용 표가 길면 표 높이를 따라 늘고 아래 칸과 겹치지 않는다. 12주 상한 리포트가 한 장에 들어가는지 테스트
- [x] D2-b 기록 탭: `.frostRow()`(행 구분선 `gridHairline`), 섹션 헤더 `label`, 체중 차트 투약일 눈금(`WeightRules.doseTicks`, 홈과 공용) + 샘플 수치 `DimensionValue`, 습관 캘린더 `BlueprintGridLines`
- [x] D2-c 설정·시트: `FormStyle.swift`(`.frostRow()`, `SectionHeaderText`)를 설정, 처방·투약·체중·운동 시트에 적용. 기본 회색 행 배경이 남던 투약·체중·처방 폼도 `frost`로

## D3 — 사람 결정 반영 (2026-10-22)

- [x] D3-a HealthKit 읽기 연동: entitlement, `NSHealthShareUsageDescription`(ko/en), 금지선 점검이 권한 문구도 본다
- [x] D3-b 리포트 기본 기간 저장: SchemaV3(`UserSettings.reportDefaultPeriod`), V1·V2 `UserSettings` 고정 사본, R12 `defaultPeriod(saved:…)`, 설정 > 리포트 "기본 기간", 마이그레이션 테스트 V2 → V3
- [x] D3-c 감량 속도 안내: CDC 주 0.5~1 kg 기준으로 R8을 kg 단위로 바꾸고 표시(`pace.source`). 문구는 "일반적인 권장일 뿐 사람마다 다를 수 있으니 의사와 상의하세요"로 끝낸다
- [x] D3-e 앱 아이콘 1차안 "겹친 유리 M" — Apple 기본 앱 유리 문법 참고, 사람 선택(B안, 막대 굵기 136). 밝은 바탕, 하늘·보라·파랑·남색 반투명 캡슐 막대 4개가 겹쳐 섞이는 M (`scripts/make_app_icon.py` → `AppIcon.png`, 대안 `liquid`·`rings`, DESIGN_SYSTEM.md 6)
- [x] 시뮬레이터 스크린샷으로 찾은 버그: 바디맵 실루엣·구역이 캔버스 밖으로 밀림(정렬 기준 누락), 예정 시간 "(금요일)" 괄호
- [x] 2차 스크린샷으로 찾은 것: 체중 차트 투약일이 전체 높이 점선이던 것을 4pt 눈금으로(사양 5.5), 습관 캘린더가 접근성 최대 글자에서 숫자가 두 줄로 쪼개지던 것 (격자만 글자 크기 상한 accessibility1)
- [x] D3-f 시뮬레이터 스크린샷 워크플로 (`screenshots.yml`, `[shots]` 커밋 또는 수동 실행, DEBUG `-route`)
- [x] D3-d 단백질 권고 범위 표시: 출처 2025 공동 권고문(감량 중 1.2~1.6 g/kg/일 제안, 일반 성인 기준 0.8 g/kg, 하루 2 g/kg 초과 지속은 피함). `protein.guide`에 "감량 중"을 밝히고 "의사와 상의하세요"로 끝낸다

## D4 — main 사양 A~E 코드 반영 (2026-10-22 통합)

main에서 따로 정한 문서 변경 A~E(2026-10-21)를 이 브랜치 문서에 합쳤다. 문서가 진실 원천이므로 아래 코드 작업이 남는다. 스키마 변경(B·C)은 출시 전 재정리로 한 번에 처리했다.

- [x] A. App Groups capability `group.com.puertpoyo.masense` + 스토어를 App Group 컨테이너 경로에 (`StoreLocation`, `ModelContainer+Masense`), 테스트·미리보기는 in-memory 그대로. 기존 기본 경로 스토어가 있으면 첫 실행에 옮김 (D4-A). 실기기 서명·기록 유지 확인은 사람 (사람 확인 대기 표 11번)
- [x] B. CloudKit 호환 스키마: `@Attribute(.unique)` 제거, 모든 저장 속성에 기본값 또는 옵셔널, 열거형 `xxxRaw` 저장 + 계산 프로퍼티. 출시 전이라 V1~V3 이력을 접고 새 `SchemaV1` 하나로 재정리 (2026-10-22 사람 결정, D4-a). `SchemaTests`
- [x] C-1. `Prescription.endDate` + 새 처방 시작 시 이전 처방 `endDate`(= 새 시작일 전날)·`isActive` 갱신 (`Prescription.activate`, D4-a)
- [x] C-2. R13 `prescriptionTimeline`·`transitionCount` + 리포트 처방 전환 세로선·라벨·요약 칸(전환 1회 이상일 때만) + 기록 탭 "처방 변경 · {메모}" 구분 행 (D4-b)
- [x] D. `CycleRules`가 `intervalDays` 대신 7일 고정, `PrescriptionSnapshot`에서 간격 필드 제거 (동작 동일, D4-c)
- [x] E. `Rules/ExportCodec.swift` + 가져오기(교체/추가, 2단계 확인) + `UTExportedTypeDeclarations`(`.masense.json`) — 지금의 JSON 내보내기를 `EXPORT_FORMAT.md` 형식으로. E-1 형식·규칙·서비스·fixture 테스트, E-2 설정 > 데이터 가져오기 시트(S6-1)·내보내기 전 안내. 실기기에서 AirDrop·파일 앱 왕복은 사람 확인
- [x] (사양 대조 중 발견) S6 설정 > 처방 "이전 처방" 접힌 목록 — 시작일~종료일, 메모, 투약 기록·처방 회차 수 (`PrescriptionHistory` + 테스트)

## D5 — 사람 요청 (2026-10-22)

- [x] 앱 버전 0.2
- [x] a. BMI 숫자 (설정 > 신체 정보에서 키 입력, 홈 체중 카드·기록 탭·리포트에 숫자만, 구간 이름 없음, R14). `UserSettings.heightCm` 추가로 SchemaV2 경량 이전 (`SchemaTests`), 내보내기 `settings.heightCm`, 금지선 점검에 구간 이름 추가
- [x] b. 투약 기록 화면 위 "지난 투약" 한 줄(사실만) + 바디맵 구역별 마지막 사용일·부위별 표 (R6 `lastUseBySite`·`lastDoseNote`, 이전 처방 기록 포함)
- [x] c. 시작 전환 화면 1초 (`SplashView`, M 마크 `SplashMark`, 시스템 시작 화면 바탕 midnight)
- [x] d. 앱 아이콘 확정안 "네이비 유리 M" — 다크 네이비 바탕, 1차안 M 그대로(굵기 비율 136) 1.28배, 유리 테두리 약간·조금 더 맑게·굴절 조금 (옵션 R1~R3 중 사람이 R2 선택). 하이라이트 그림 요소 없음. 중간에 굵기 155 `glass`·끝 반사 `clear`안을 거침 (`make_app_icon.py navy`, `SplashMark`도 같이)

## D6 — 쓸모·후킹 (2026-10-23 사람 결정)

게임식 장치(연속 기록·배지·랭킹·축하)는 COMPLIANCE 2.1-4로 쓰지 않는다. "필요한 순간에 한 번에 끝나게"와 "기록이 진료에 바로 쓰이게"로 붙잡는다.

- [x] a1. 알림에서 바로 기록·1시간 뒤 다시 (R4-1, `NotificationActions`, `NotificationResponder`, `AppRouter`)
- [x] a2. 지난 투약 한꺼번에 입력 + 부위 모름 (사람 결정: 부위 모름 허용) — R3-1 `BackfillRules`, `BackfillSheet`(S2-1), 오늘 1-1a 안내 카드, 기록 탭 버튼·부위 고치기(`SiteEditSheet`), `siteRaw "unknown"`
- [x] a3. 진료 때 물어볼 것 메모 — `ClinicQuestion` 모델, SchemaV3(1.2.0) 경량 이전 (사람 결정), R15, 리포트 G 위 섹션, 리포트 탭 카드·오늘 진료 카드·`ClinicQuestionsSheet`(S5-1), 내보내기 `clinicQuestions`
- [x] b1. 홈·잠금화면 위젯 — 위젯 확장 타깃 `MasenseWidgets`(`com.masense.app.widgets`, App Group 같은 ID), `Shared/WidgetSnapshot` JSON, `WidgetRules`·`WidgetService`, SCREENS 위젯. 실기기 확인은 사람 (사람 확인 대기 13번)
- [x] b2. 투약일 Live Activity — `NSSupportsLiveActivities` (사람 결정). 서버가 없어 투약일에 앱을 열었을 때만 시작, 기록하면 끝 (`Shared/DoseDayActivity`, `LiveActivityRules`, `LiveActivityService`, `DoseDayLiveActivity`, SCREENS Live Activity)

## D7 — 사람 요청 (2026-10-23)

약 이름(상표명)은 쓰지 않고 "펜"으로 (COMPLIANCE.md 2.1-2). 용량(mL) 표시는 넣지 않기로 결정.

- [x] a. 오늘 화면 "남은 펜" 카드 — 펜 그림(남은 회차 채움), 남은 펜·회차·소진 예상, 처방 메모 그대로. 설정 > 처방에도 (R13-1 `penStatus`)
- [x] a-2 (2026-10-24 사람 설명: 펜은 한 번에 한 방, 패키지 하나에 펜 4개 = 한 달치) — 처방 입력을 "1회용 펜(기본) · 패키지 수"로, 그림은 패키지(펜 4개)마다 상자, 투약 기록 회차 "패키지 m의 k번째 펜". 저장 구조는 그대로(펜당 회차 1)
- [x] b. 체중 추이 확대 그래프 — 오늘 체중 카드 "추이 보기" → S10, 4주·12주·6개월·전체, 측정값 점 + 주 평균 선, 투약일 눈금, 시작 대비 변화 숫자 (목표선 없음, R7 `trend`)
- [x] c. 주 1회 체중 기록 알림 — 요일·시각 선택(기본 투약 요일 아침 8시), 그날 기록했으면 보내지 않음, 알림에서 체중 입력 시트. `UserSettings` 필드 4개, SchemaV4(1.3.0) 경량 이전 (사람 결정), R4-2, 내보내기 `settings.weightReminder*`
- [x] d. 처방 구간 색 (2026-10-24 사람 결정) — 용량 단계별 색은 COMPLIANCE 2.1-1로 거절, 대신 처방이 바뀐 구간을 4색으로 돌려 구분 (R13-2 `colorSlots`). 남은 펜·기록 탭·설정 이전 처방·리포트 C

## D8 — 콘텐츠 (2026-10-24 사람 결정)

기록에서 나오는 콘텐츠부터. 칭찬·응원·용량·경쟁·커뮤니티 없이 사실과 숫자만.

- [x] a. 주간 정리 — 오늘 1-1c 카드(닫기), 기록 탭·카드에서 S11 목록 (R16)
- [x] b. 오늘 화면 사실 한 줄 — 투약일·남은 펜·체중 기록 없음 중 하나, 하루 닫기 (R17)
- [x] 다음 후보 → D9로 진행 (2026-10-24 사람 "풀푸시")

## D9 — 콘텐츠 2 (2026-10-24 사람 결정 "풀푸시")

- [x] a. 체중 그래프 끝 날짜 라벨·마지막 점이 가장자리에서 잘리던 것 (x축 오른쪽 여백, y축 위아래 여백)
- [x] b. 패키지 정리 — 4회를 다 쓴 묶음마다 R16과 같은 숫자 (R18). 오늘 1-1c 자리 7일, S11 "주 / 패키지" 세그먼트
- [x] c. 증상 흐름 + 물어볼 것에 넣기 — S12 (R19). 기록 탭 컨디션·리포트 탭·진료 준비에서 연다. S5-1에 사실 문장을 채워 연다
- [x] d. 알아 두기 S13 — 단백질 식품 예시, 맨몸 근력 예시(WHO 2020 한 줄), 진료 준비 목록. 오늘 맨 아래 한 줄·진료 카드 "진료 준비"·설정 정보. 문구는 사람 검토 대기 (사람 확인 14)

## D10·D11 — 사람 요청 (2026-10-24~25)

- [x] 바디맵 거울 보기, 곡선 한 줄 유리 실루엣 (시안 B)
- [x] 오늘 화면 아래 맨몸 근력 예시 카드 (1-7), 습관 칩 한 줄
- [x] D11 체중 디테일: Apple Health 체지방률 읽기(SchemaV5, 경량 이전, 권한 항목 추가), 오늘 체중 카드 체지방률·제지방량 셀, 추이 화면 값 선택·점 눌러 보기, 최근 기록이 없을 때 마지막 기록 구간 (R7-1). 동기화 범위 52주. 판단 라벨 없음
- [x] 사람: 공개한 개인정보 처리방침(Vercel)에 체지방률 문구 반영 후 다시 배포 (`docs/privacy/index.html`) — 2026-10-27 배포

## D12 — 마선생 한마디와 캐릭터 (2026-10-25 사람 결정)

- [x] 톤 규칙 변경: 따뜻한 기록 선생, 과정만 응원 (CLAUDE.md, COMPLIANCE 3.1)
- [x] 캐릭터 `MasenseCoach` (안경 선생님 + 체크리스트, 의사 표시 없음, 앱 안에서만)
- [x] 오늘 1-0 마선생 한마디 (R20): 사실 한 줄을 대신해 캐릭터 말풍선으로, 상황별 + 일반 한마디 8개, 하루 닫기
- [ ] 사람: 한마디 문구 검토 (`Localizable.xcstrings`의 `coach.*`)

## D13 — 바디맵 여/남 그림, 맑은 유리 (2026-10-25 사람 결정)

- [x] 여/남 실루엣(참고 이미지 비율, 직접 그림), 시안 A 맑은 유리, 알약 구역·팔 날짜 바깥, 누르는 영역 30pt
- [x] 건강 앱 생물학적 성별 읽기(권한 항목 추가) → 없으면 남성, 설정 > 신체 정보에서 바꿈. UserDefaults에만 둠 (`BodyFigureRules`)
- [x] 사람: 처리방침(Vercel) 다시 배포 — 체지방률·성별 문구 (2026-10-27)

## D14 — 오늘 화면 한눈에 (2026-10-25 사람 요청)

- [x] 카운트다운 아래 한눈에 카드: 작은 바디맵(지난 부위 표시) + 체중·남은 펜·지난 부위 (SCREENS 1-0a)

## D15 — 오늘 화면 통폐합 (2026-10-25 사람 요청)

- [x] 한눈에를 카운트다운 카드 안으로, 체중·남은 펜 카드에서 중복 숫자 제거, 값 글씨 키우고 간격 줄임

## D16 — 피트니스 운동 기록 연동 (2026-10-25 사람 결정)

- [x] 건강 앱의 모든 운동을 가져옴: 근력 계열 → 근력, 걷기·하이킹 → 걷기, 요가·필라테스 등 → 스트레칭, 나머지 → 새 종류 "유산소". 이번 주·주간 정리는 "걷기·유산소 등"으로 셈

## D17 — 남은 펜 카드에 처방 메모 크게 (2026-10-25 사람 결정)

- [x] 펜 그림 오른쪽에 "처방 메모" 라벨 + 사용자가 적은 그대로를 가로로 크게 (예: 사용자가 적은 용량). 앱은 해석·계산하지 않음. 비어 있으면 설정 위치 안내

## D18 — 마선생 한마디를 자리별 팝업으로 (2026-10-25 사람 요청)

- [x] 맨 위 고정 카드 대신, 스크롤하다 카드 자리에 닿으면 화면 아래에서 한 줄이 튀어나오는 팝업 (R20-1, SCREENS 1-0). 기록·리포트 탭은 열 때
- [x] 자리마다 하루 한 번, 같은 한 줄 하루 한 번, 6초 뒤 들어감, 누르거나 밀면 닫힘, 동작 줄이기 대응
- [x] 캐릭터 얼굴 더 귀엽게 다시 그림, 30대 중반 느낌으로 (DESIGN_SYSTEM 6-1)
- [x] 한 줄마다 말투 3가지로 다양하게, 말 걸기(주제 5개를 골라 묻는 대화, R20-2). 자유 입력 대화는 넣지 않음
- 10단계 체형 그림(키·체중으로 단계 판정)은 COMPLIANCE 2.1-6·2.2로 넣지 않음 (2026-10-25 재요청에도 유지)

## D19 — 마선생 추가 업데이트 (2026-10-27 사람 결정)

- [x] 표정 5가지, 말에 맞춰 바뀜 (R20-3, DESIGN_SYSTEM 6-1)
- [x] 기록 직후 한마디: 오늘 화면의 투약·컨디션·체중·단백질·운동 기록 뒤 (SCREENS 1-0)
- [x] 말 걸기 주제 4개 추가: 물·잠·체중·컨디션 (R20-2)

## D20 — 대규모 업데이트 (2026-10-27 사람 결정, `docs/PROPOSAL_D20.md`)

결정: 사진은 카메라 + 앨범, 검사지 사진만 저장(식사 사진은 저장 안 함), 탭 4개(오늘/기록/진료/리포트), 리포트에 최근 검사 넣기.

- [x] SchemaV6: `ClinicVisit`·`LabResult`·`ClinicPhoto`, 내보내기 `clinicVisits`·`labResults`(사진 제외), 교체 가져오기에서 사진 유지
- [x] 진료 탭(S14): 다음 진료·물어볼 것·진료 기록 추가·최근 검사·항목 기록. 진료 기록 시트(S14-1)에서 검사지 사진 글자 읽기(R21)
- [x] 리포트 "최근 검사" (항목별 최근 값 6개, 숫자·날짜만)
- [x] 사진으로 단백질 확인(S7-1, R22): 종류만 짐작, 양은 다시 묻기, 마선생 "약 n g"
- [x] 정보 카드 "체중이 빠질 때 머리카락 빠짐", 단백질 식품 예시에 1회 분량, 증상 "머리카락 빠짐"
- [x] 오늘 화면 재구성(S1): 빠른 기록 줄, 정리·진료 한 줄, 펜·체중 추이·근력 예시는 다른 화면으로
- [x] 기록 탭 날짜 중심(S4, R23): 주 달력 + 하루 카드 + 모아 보기, 예전 목록은 종류별 보기
- [x] 카메라 권한 문구, 개인정보 처리방침(3-1) — Vercel 배포 완료 (2026-10-27 사람, `npx vercel --prod`)

## D21 — 오늘 화면 실루엣·펼침 배치 (2026-10-27 사람 요청)

- [x] 한눈에 실루엣을 세 줄 높이의 90%로, 최근 4회 부위를 흐려지는 단계로 (SCREENS 1-0a)
- [x] 펼칠 때 접힌 배치 1초 유지 → 0.8초 넓은 배치 (`UnfoldLayout`, R24). 앱이 앞에 있을 때부터 셈, 접기·회전·동작 줄이기는 바로
- [x] 가로 펼침 2단 (왼쪽 마디 카드·빠른 기록, 오른쪽 오늘의 마디), 세로 1단
- [x] D21-1 한눈에 남은 펜을 "1/4개"(패키지 전체 중 남은 펜)로, 쓴 수 표기는 뺌 (2026-10-27 사람 요청)
- 사람 확인: 접히는 기기 실기기에서 유지·애니메이션 박자가 Sift와 같은지

## D22 — 설정에 빌드 번호·오픈 베타 안내 (2026-10-28 사람 요청)

- [x] 설정 > 정보 버전을 "0.2 (빌드)"로, 오픈 베타 안내 한 줄 (`AppConfig.isOpenBeta`, 정식 출시 때 끔)

## D23 — iPhone Duo 펼침 UI (2026-10-30 사람 요청 "듀오 UI 최적화")

- [x] 기록·진료·리포트 탭도 가로 펼침 2단 (`UnfoldColumns`, R24 같은 규칙). 리포트는 오른쪽 절반이 A4 미리보기
- [x] CI·TestFlight 빌드를 Xcode 27.1(iOS 27.1 SDK, 러너 `xcode-27`)로. 그 전 SDK로 빌드하면 펼친 화면에서 가운데 호환 크기(검은 여백·펼치기 버튼)로 뜬다
- [x] iPhone 가로 방향 지원 (Info.plist `UISupportedInterfaceOrientations~iphone`에 LandscapeLeft·Right). 안쪽 화면은 방향 설정과 무관하게 크기만 따른다
- [x] D23-1 접힌 화면의 옆 탭 레일은 빌드 17·18에 넣었다가 뺌 (빌드 19). iOS 27.1이 상태 표시줄이 옆에 있으면 탭 바·위 버튼을 스스로 세로로 놓는데(실기기 확인), 앱 레일은 그 탭 바를 숨기고 내용 위에 겹쳐 떴다. 빌드 17의 남색 화면 멈춤도 이 레일의 안전 영역 순환이었다
- 사람 확인: Duo 실기기에서 펼친 리포트·기록·진료 탭 2단, 접힌 화면 가로에서 오늘 화면이 2단으로 바뀌는 게 거슬리지 않는지 (폭 640pt 이상이면 2단)

## D24 — 기록 탭 몸 추이 그래프 (2026-10-30 사람 요청)

- [x] 측정값을 이은 선, 측정 없는 주에서 끊음 (`WeightRules.lineSegments` + 테스트). 체중 추이 시트도 같은 선
- [x] 기록 탭 맨 위 몸 추이 카드: 체중·체지방률·제지방량 겹쳐 보기, 이름 눌러 켜고 끄기, 둘 이상이면 자기 범위로 맞춤 (`normalized` + 테스트), 눌러 그날 값
- [x] 겹친 선 색 구분됨, 처음엔 셋 다 켬 (2026-10-30 사람 확인·결정)
- [x] D24-1 핀치로 가로 기간 (`zoomedWeeks`·`allWeeks` + 테스트), 기간 표시, 기간별 가로 눈금
- 사람 확인: 핀치 단계가 자연스러운지, 그래프 누르기(그날 값)와 핀치가 서로 방해하지 않는지

## D25 — 투약 시각 30분 단위 (2026-10-31 사람 결정)

- [x] 기본은 지금 기준 가장 최근 30분, 그대로 저장하면 끝 (`DoseTimeRules` + 테스트)
- [x] 투약 기록 시각 옆 30분 앞뒤 버튼, 가운데 시각을 누르면 30분 간격 달력·휠. 처방 예정 시각도 30분 간격
- 사람 확인: 투약 기록 한 번에 저장되는지, ± 버튼 위치

## D26 — iCloud로 여러 iPhone 동기화 (2026-11-01 사람 결정)

- [x] iCloud 켬 (entitlements·Background Modes·`iCloudSyncEnabled`), 시뮬레이터·테스트·예시 데이터는 기기 안만 (`usesCloudSync`)
- [x] 중복 정리 `SyncMergeRules`·`SyncMergeService` + 테스트, iCloud 변경 도착 시 정리·알림·위젯 다시 맞춤, 새 기기 온보딩 건너뜀
- [x] 건강 앱 가져오기: 동기화 중엔 "이 기기에 없음"을 삭제로 보지 않음 + 테스트
- [x] 앱 문구·처방침(PRIVACY.md, privacy/index.html)·TestFlight 설명을 "내 기기와 개인 iCloud"로
- [x] DEBUG 전용 CloudKit 스키마 만들기 버튼
- 사람 할 일: TESTFLIGHT.md 7의 1~5 (Xcode 실기기 실행 → 스키마 버튼 → CloudKit Console 배포 → 두 iPhone 확인 → Vercel 재배포)

## D27 — 새 펜 받음 (2026-11-01 사람 요청)

- [x] 펜 현황 "새 펜 받음": 패키지 수만큼 펜 추가, 다음 진료일 같이, 처방이 바뀌면 새 처방으로 (`RefillSheet`, `penCount(afterAdding:)` + 테스트)
- [x] 남은 펜 0이면 오늘 화면 펜 줄에 "새 펜을 받았으면 눌러서 추가"

## D28 — 진료 탭 대폭 업데이트 (2026-11-01 사람 요청)

- [x] 다음 진료 예약(날짜·시각), 상태별 카드(예약 없음·앞으로·오늘·결과 적기·다음 예약), 당일 알림 2시간 전 (`ClinicRules` + 테스트, `NotificationRules` 테스트)
- [x] 캘린더에 추가 (시스템 일정 편집 화면, 권한 없음)
- [x] 진료 결과: 의사 코멘트, 받은 펜(패키지 수·처방 메모 적은 그대로·남은 펜에 더하기), 다음 진료 예약을 한 화면에서
- [x] 받은 펜 기록 `PenSupply` (SchemaV8 1.7.0, 새 모델만 추가) + 내보내기 `penSupplies` + 이전·내보내기 테스트. "새 펜 받음"도 기록
- [x] 진료 기록 아카이브: 진료·펜 받음 날짜순, 받은 패키지 알약·처방 메모·코멘트, 받은 패키지 합계
- 사람 할 일: 스키마가 바뀌었으므로 TESTFLIGHT.md 7의 1~3(Xcode 실기기 실행 → CloudKit schema 버튼 → Console 배포) 다시
- 다음 제안: `docs/PROPOSAL_CLINIC.md`

## D29 — 진료 탭 "지금 처방" 카드 (2026-11-01 사람 요청)

- [x] 설정에만 있던 처방(요일·시각, 남은 회차·펜 그림, 소진 예상, 처방 메모)을 진료 탭 카드로, 새 펜 받음·처방 수정·새 처방 시작

## D30·D31 — 마선생 대화 풍부하게, 탭 3개 (2026-11-01 사람 요청)

- [x] D31 탭: 오늘 · 기록(날짜별·진료·리포트) · 설정, 아이콘 해·책·톱니
- [x] D30 상황별 첫 인사(시간대 4×3말투), 상황 맞춤 주제 순서 (`suggestedTopics`·`greeting` + 테스트)
- [x] D30 "마선생에게 물어보기": 규칙 분류 → 기기 안 Apple Intelligence 분류(있을 때, 보기 중 하나만) → 고정 대답 (`CoachIntentRules` + 테스트, `CoachIntentService`)
- [x] D30 의사 질문은 "의사와 상의" 고정 문장 + "물어볼 것에 담기"
- 사람 확인: Apple Intelligence가 켜진 기기에서 애매한 질문이 알맞은 주제로 가는지, 탭 3개 배치가 직관적인지

## R0.6 — 0.6 출시 준비 (2026-11-08 사람 요청 "0.6으로 올려야 하는데 사용성이나 업데이트할 포인트")

- [x] `MARKETING_VERSION` 0.3 → 0.6 (앱·위젯 6곳)
- [x] 건강 앱 사용 설명의 "데이터는 이 기기에만" → "이 기기와 본인 iCloud에만, 운영자 서버로 보내지 않음" (iCloud 동기화 뒤 맞지 않던 문구, 심사 거절 위험)
- [x] App Store "이번 버전의 새로운 기능" 0.6 문구 (APP_STORE.md 1)
- 사람: 처리방침 재배포(수면 항목), 스크린샷 다시 찍기(탭 3개·잠 흐름·매운맛 반영), 오픈 베타 심사 결과 확인
- 오픈 베타는 최소 4주, 1.0 날짜는 베타가 끝날 때 정함 (2026-11-09 사람 결정). 1.0 전 필수: 건강 앱 데이터 iCloud 동기화 분리(5.1.3), 계정 유형 확인(5.1.1(ix)), 인앱 구매 등록. 리스크 페이지 https://claude.ai/artifact/NdqLySw8H3kcbmsyhzMdoV
- [x] PROPOSAL_U1 A1·A2·A3·A4·A5·B1·B2·B3·C1·C2·C3 반영 (D46, `RecordUndo`·`ProteinRules.recentCombos` + 테스트). D1·D2 남음

## D55 — 1.0 품질 다듬기 (2026-12-09 사람 요청 "마선생 퀄리티 극대화", 새 기능 없이)

역제안 문서의 Claude 몫(A8·A9·A10·B3·B4·B5)과 충돌·경계·접근성·현지화 점검. 결제 구성(B1·B2, `isOpenBeta`)과 스토어 문구는 건드리지 않는다.

- [x] main CI 복구: 쉬는 중 모드 뒤 스키마 이름·내보내기 버전 기대값
- [x] A8 업로드 Xcode 확인: 러너의 Xcode 27.1 (27A9275)은 2026-10-15 정식 출시판. `testflight.yml`에 베타 Xcode면 멈추는 단계
- [x] A9 V1 저장소(모든 종류의 기록) → V10 한 번에 이전 + 쉬는 기간 저장 + 다시 열기 테스트 (`schemaV1StoreWithEveryRecordSurvivesFullChainAndReopen`)
- [x] B3 평가 요청: 첫 리포트 내보내기 다음 날 오늘 화면에서 한 번 (R33, `ReviewPromptRules` + 테스트)
- [x] B4 의견 메일 본문에 기기 모델 식별자·언어·지역·글자 크기·iCloud 상태 (건강 기록 없음), 메일 앱이 없으면 주소 복사 안내
- [x] B5 오늘 카운트다운 카드 "예정 시간" 칸: 큰 날짜 + 요일·시각 + 다음 진료 한 줄
- [x] A10 실기기 한 바퀴 대본 (35분, Claude 문서 https://claude.ai/artifact/4yGSNvzK1sHpSxx77VSxnV) — 실행은 사람
- [x] 스크린샷 워크플로 품질 점검 모드(`audit=true`): 모든 화면을 접근성 최대 글자(ax5-)·영어(en-)로 촬영
- [x] 촬영에서 찾은 것: 접근성 크기에서 폼 행 이름·값이 엇갈려 읽힘("투약 목요일 오후 / 요일 8:00"), 날짜 고르기 이름이 한 글자씩 쪼개짐("시 / 각") → `AccessibilityFormStyles`(접근성 크기에서만 위아래로). 그래프 축 날짜 겹침 → 그래프 글자 상한 xxxLarge. 영어 "1 days before"·"1 symptoms" 등 단수·복수 40개 (`EnglishPluralTests`)
- [x] 워치 앱 개인정보 매니페스트(UserDefaults CA92.1) 추가, App Store 빌드에서 "TestFlight 피드백" 안내 숨김(`isTestFlightBuild`), 검사 수치 입력의 nan·inf 막기
- [x] 사람: 유료 결정 뒤 `isOpenBeta` 정리 — D56에서 false로 (d8bfd8d) (지금 그대로 내면 설정 > 구매에 "오픈 베타 동안 무료" 문구가 1.0에도 보인다)

## D54 — 치료 쉬는 중·끝냄 (2026-12-09 사람 결정 "4번 적용", "1.0에 넣기 (12/18 전)", 역제안 C1)

- [x] `TreatmentPause` 모델 추가, SchemaV10(1.9.0) 경량 이전. 워치 저장소에도 추가, 전체 삭제 때 지움
- [x] R29 규칙: 쉬는 주는 누락·회차에서 빠지고, 쉬는 중엔 앞 마디·투약 알림·소진 예상 없음, 다음 투약은 `.paused` (`PauseRules`, `CycleRules` + `PauseRulesTests`, V9→V10 이전 테스트)
- [x] 오늘 화면 쉬는 중 카드(다시 시작·투약 기록), 설정 > 처방 "치료 쉬기·마침", 리포트 칸 "쉼", 위젯·워치·Siri 문구 (한·영)
- [x] 처리방침에 "치료를 쉬거나 마친 기간" 추가, 시행일 2026-12-09
- [x] CloudKit 운영 스키마 배포 — 2026-12-17 개발 스키마를 iPhone Duo에서 `-initCloudKitSchema`로 만들고(CD_TreatmentPause 추가) Console에서 Production 배포, 운영에 CD_TreatmentPause 확인
- [x] 처리방침 재배포 (2026-12-09 시행본) — 2026-12-16 Vercel
- [ ] 실기기 확인: 쉬기 → 투약 알림이 사라지는지, 다른 iPhone·워치에도 쉬는 중으로 보이는지, 다시 시작 → 알림이 돌아오는지

## D53 — 0.9 기록이 저절로 (2026-11-28 사람 결정 "권한 두 가지도 넣어")

- [x] 한 주 정리 알림: 구간(투약 요일부터 7일) 마지막 날 저녁 8시에 그 주 기록을 숫자로 한 줄. 기록이 없으면 보내지 않음, 다른 마선생 알림이 있는 날은 양보, 마선생 알림 설정을 따름 (`WeeklySummaryRules.noteParts` + 테스트)
- [x] 워치에서 Siri·단축어 "투약 기록"·"다음 투약 언제" (`WatchDoseIntents.swift`)
- [x] 마선생 말투를 내 기기끼리 맞추기: iCloud 키-값 저장 Capability 추가 (앱·워치), 말투 한 가지만 둠 (`CoachToneSync`). 전체 삭제 때 함께 지움
- [x] 걸음 수·물 섭취를 건강 앱에서 읽어 기록 탭 하루 카드에 숫자만. 저장하지 않음 (D49). 건강 앱 읽기 항목 2개 추가, 사용 설명·처리방침(2026-11-28 시행)·심사 메모 갱신
- [x] 리포트 영어판: 리포트 화면에 "영어로 보기" 스위치. 미리보기·PDF가 함께 바뀜. 직접 적은 메모는 적은 그대로 (`ReportLanguage`)
- [x] 0.9 (50) TestFlight 업로드 (iCloud 키-값 권한 추가 뒤에도 서명 통과)
- [ ] 사람: 처리방침 재배포 (TESTFLIGHT.md의 저장소 밖 복사본 방법), 시행일 2026년 11월 28일 확인
- [ ] 실기기 확인: 말투가 다른 기기·워치로 넘어가는지, 건강 앱 권한 창에 걸음 수·물이 뜨는지, 워치 Siri

## D52 — 0.8 다듬기 (2026-11-27 사람 결정 "전부 진행": A~E)

- [x] A 부위 없이 넣은 최근 기록(7일 안)이 있으면 오늘 화면에 "부위 넣기" 카드 (`SiteRules.recentDoseMissingSite` + 테스트)
- [x] B 위젯 기록 되돌리기: 누른 뒤 10분 동안 위젯에 "되돌리기". 부위를 이미 넣은 기록은 지우지 않음 (`QuickLogUndoState`, `QuickLogService.undo` + 테스트)
- [x] C 워치 컴플리케이션 백그라운드 새로 고침 (약 한 시간 간격, 시스템이 정함)
- [x] D Siri가 "마센세"·"Masense"로도 알아듣게 (`INAlternativeAppNames`, Info.plist 키 추가 — 사람 허락)
- [x] E 잠금 화면 위젯(직사각형)에서도 기록·되돌리기
- [x] 0.8 (49) 푸시 — TestFlight 업로드 결과는 워크플로에서 확인
- [ ] 실기기 확인: 되돌리기 뒤 위젯·알림이 맞는지, 워치를 열지 않아도 시계 화면이 바뀌는지

## D51 — 0.8 기록을 더 빨리, 워치 완성 (2026-11-12 사람 결정 "0.8 개발 진행하자 1·2·3·4", IDEAS_AFTER_0.7.md)

- [x] Siri·단축어 "투약 기록"·"다음 투약 언제" (`Intents/DoseIntents.swift`, App Intents). 부위 기록 없음으로 넣고 앱에서 고침, 같은 마디에 두 번 넣지 않음 (`QuickLogRules` + 테스트). 문구에 약 이름 없음
- [x] 위젯에서 바로 투약 기록: 예정일·지난 뒤에 홈 위젯에 버튼. 위젯은 저장소를 열지 않고 누른 시각만 App Group에 남기고(`QuickLogQueue`), 앱이 깨어날 때 저장소에 넣음 (`QuickLogService.drain`)
- [x] 워치에서 컨디션 체크: 24·48시간 창이 열리면 워치 첫 화면에 줄이 생기고, 증상을 누를 때마다 강도 0→3, 식욕. 컨디션 알림을 워치에서 누르면 바로 열림 (`WatchConditionView`)
- [x] 워치 컴플리케이션: 새 타깃 `MasenseWatchWidgets`(번들 ID `com.masense.app.watchkitapp.widgets`), 워치 앱이 워치의 App Group에 요약을 쓰고 컴플리케이션이 읽음. 워치 앱·확장에 App Group Capability 추가
- [x] 사람: Xcode에서 MasenseWatch(App Groups)와 MasenseWatchWidgets 서명 (2026-11-12 화면으로 확인)
- [x] 0.8 (48) TestFlight 업로드 (첫 시도는 새 타깃 프로파일을 못 찾아 실패, 다시 돌려 성공)
- [ ] 실기기 확인: Siri가 한국어 문구를 알아듣는지, 위젯 버튼 뒤 알림이 다시 맞춰지는지

## B0.7 — 0.7 오픈 베타 (2026-11-10 사람 요청 "0.7 업데이트 후 오픈 베타 준비")

- [x] 0.7 (47) TestFlight 업로드 (워치 서명은 사람이 Xcode에서 한 번 설정, 다시 돌려 성공)
- [x] 테스터 안내(BETA_GUIDE.md)에 워치 앱·베타 무료·일정 옮기기, TESTFLIGHT.md 3절 테스트할 내용·심사 메모, 6절 0.7 올리는 순서
- [x] 사람: 처리방침 재배포 (2026-11-09 시행본, 저장소 밖 복사본으로 올림), Open beta 그룹에 0.7 (47) 추가 후 심사 제출 (2026-11-11 심사 대기 중)
- [ ] 사람: 베타 심사 결과 확인, 워치 실기기 확인
- [ ] 사람: 테스터에게 안내문 보내기. 베타는 최소 4주, 정식 출시는 2026년 말 목표

## D50 — Apple Watch 앱 (0.7, 2026-11-09 사람 결정)

- [x] 0.7 (47) 업로드 — R1·워치 앱·오픈 베타 무료. 워치 서명이 막히면 TESTFLIGHT.md 6-0

- [x] watchOS 타깃 `MasenseWatch` (watchOS 10+, iPhone 앱에 포함), iCloud(CloudKit) 처방·투약·컨디션
- [x] 다음 투약 카드, 투약 기록(부위 목록), 마선생 묻기(고정 대답, 얼굴), 알림에서 투약 기록으로
- [ ] 사람: Mac Xcode에서 워치 타깃 서명·iCloud 한 번 (TESTFLIGHT.md 6-0), 워치 실기기 확인
- 다음: 워치 컴플리케이션(다음 투약 D-n), 매운맛 설정 워치로 가져오기

## D49 — 건강 앱 데이터를 iCloud 동기화에서 뺌 (R1, 2026-11-09 사람 결정)

- [x] `HealthCache` (메모리 + App Group 파일, 백업 제외), `HealthSyncService`가 캐시를 채우고 SwiftData의 예전 건강 앱 행을 지움 + 테스트
- [x] 오늘·기록·리포트·주간 정리·알림·마선생 상황이 직접 입력 + 캐시를 합쳐 봄. 기록 탭 체중 목록·하루 카드에 건강 앱 줄
- [x] 건강 앱 사용 설명·개인정보 처리방침(시행 2026-11-09) 갱신. 스키마 변경 없음 (운영 스키마 배포 불필요)
- 사람: 처리방침 재배포

## D48 — 오픈 베타 동안 리포트 무료 (2026-11-09 사람 결정)

- [x] `AppConfig.isProUnlocked` (구매 또는 오픈 베타), 리포트 내보내기·테마, 설정 구매 칸 안내 + 테스트. 1.0에서 `isOpenBeta = false`

## D47 — 마선생 알림 (2026-11-09 사람 결정 "기본 켬")

- [x] `NotificationRules.coachReminders` 진료 전날·펜 마지막 날·기록 빔, 하루 하나 + 테스트 (R32)
- [x] 설정 > 알림 "마선생 알림" (기본 켬), 매운맛 문장

## D45 — 일정 옮기기·지난 투약 고치기 쉽게 (2026-11-08 사람 요청)

- [x] `ScheduleShiftRules` 차이·옮기기·겹침 확인·다음 예정 + 테스트 (R31)
- [x] 투약 기록·투약 고치기에 "다음부터 이 요일로" 칸, 투약 고치기에서 날짜까지
- [x] 오늘 화면 예정 시간 칸 "바꾸기"(ScheduleSheet), "지난 투약 고치기", 지난 부위 줄 → 고치기, 기록 탭 투약 줄 누르면 고치기

## D44 — 마선생 기록·진료 제안 (2026-11-08 사람 요청)

- [x] `CoachFactsRules` 진료 임박·물어볼 것 빔·반복 증상·컨디션 빔·펜 부족·기록 빔 + 테스트 (R30)
- [x] 자리별 제안 순서 `factLines`, 말 걸기 첫 인사·주제 순서 반영 + 테스트
- [x] 기록 탭도 실제 기록으로 상황을 봄 (`CoachContextService`), 기록 탭 왼쪽 위 얼굴 (D43)

## D42 — 마선생 매운맛 (2026-11-06 사람 요청)

- [x] 설정 > 마선생 > 말투 순한맛·매운맛 (`CoachTone`, 기기 설정)
- [x] 빨간 배경판 얼굴 다섯 표정 (SVG 배경 색만 바꿔 Playwright로 렌더, `docs/design/coach/spicy/`)
- [x] 매운맛 문장 28줄 × 3 (`.spicy` 키), 다정해야 하는 줄은 순한 문장 유지 (`alwaysMildBases` + 테스트)
- [x] 말풍선 테두리·그림자 `Color.ember`

## D41 — 설정 맨 아래 관리자 표시 (2026-11-03 사람 요청)

- [x] 달 마크 + 관리자 Hanpark

## D40 — 오픈 베타 준비 (2026-11-03 사람 요청)

- [x] 설정 > 정보 "의견 보내기" (버전·빌드·기기 자동 기입, `AppConfig.feedbackMailURL` + 테스트)
- [x] 테스터 안내문 `docs/BETA_GUIDE.md`, App Store Connect 공개 링크 절차 `docs/TESTFLIGHT.md` 6, 테스트 정보 문구 갱신
- [x] ASC 외부 그룹 "Open beta" + 공개 링크 `https://testflight.apple.com/join/XkVYdMBt`, 빌드 43 추가 (2026-11-03). BETA_GUIDE에 링크 채움
- 사람: 베타 앱 심사 통과("테스트 중") 확인 뒤 안내문 배포, 처리방침 재배포
- [x] `MARKETING_VERSION` 0.3 유지 (2026-11-03 사람 결정 "0.3으로 빌드 진행"), 오픈 베타 첫 빌드 43

## D39 — 사진 확인 더 잘 맞게 (2026-11-03 사람 요청 "비전 체크가 썩 작동 안 하네")

- [x] 여섯 조각으로 나눠 분류하고 합침, 확신도 0.08 (`cropRects`·`merged` + 테스트)
- [x] 사진 속 글자(포장·메뉴판) → 식품, 영양성분표 "단백질 n g" → 포장 단위 (`foods(fromText:)`·`labelProteinGrams` + 테스트)
- [x] 시트에 "사진에서 본 것" 줄과 "다시 찍기", 안내 문구에 영양성분표 권유
- 사람 확인: 실제 식사 사진으로 짐작이 나아졌는지. 여전히 못 맞히면 "사진에서 본 것" 줄을 찍어 보내 주면 이름을 더 매핑한다

## D38 — 바디맵 복부 위치·L/R (2026-11-02 사람 요청)

- [x] 복부 네 구역을 배꼽 가까이, 부위 이름 L/R, 오늘 화면 그림에 L/R

## D37 — 잠 흐름 (2026-11-02 사람 결정)

- [x] 건강 앱 수면 읽기 (`sleepAnalysis`, 사용 설명·개인정보 처리방침 갱신, 시행 2026-11-02)
- [x] `SleepRules` 밤 묶기·투약 후 며칠째 흐름·평균 + 테스트 (R29)
- [x] 기록 탭 모아 보기 "잠 흐름", 하루 카드 그날 잠, 리포트 잠 한 줄, 물어볼 것에 넣기
- 사람: 개인정보 처리방침 다시 배포 (`cd ~/Developer/Ma-Sense/docs/privacy && npx vercel --prod`)

## D36 — 몸 추이 카드 읽기 쉽게 (2026-11-02 사람 요청)

- [x] 기준 값(처음엔 체중) 최근 값을 맨 위에 크게, 이름 칩으로 기준 바꾸기, 기준 값만 실제 눈금·점 숫자, 나머지는 흐린 선 (`focusRange`·`rescaled`·`labeledIndices`·`axisDays` + 테스트)
- [x] 곡선 대신 직선, 날짜 눈금 처음·가운데·끝
- [x] 기록 탭 전환을 오른쪽 탭 막대 위 빈 자리에 세로로 (`trailingRailWidth` + 테스트)

## D35 — 마선생 나올 때 움직임 (2026-11-02 사람 요청)

- [x] 표정에 맞춰 통통(기쁨·윙크)·부르르(생각)·살짝 커짐(다정), 웃음은 말투마다 돌림 (`CoachEntrance` + 테스트, 키프레임 0.6초). 말이 바뀔 때마다 다시, 동작 줄이기면 없음

## D34 — iCloud 켜지지 않던 원인 고침 (2026-11-01, 빌드 33 오류 전체)

- 원인: CloudKit은 모든 관계가 옵셔널이어야 하는데 `Prescription.doses`·`Dose.conditionChecks`가 옵셔널이 아니었다 (Core Data 134060)
- [x] SchemaV9(1.8.0): 두 관계를 옵셔널(`doseList`·`checkList`, 저장 이름은 `doses`·`conditionChecks` 그대로 originalName). 코드는 옵셔널 아닌 `doses`·`conditionChecks`로 그대로 읽고 씀
- [x] V1~V8은 `SchemaV1.Prescription`·`Dose`·`ConditionCheck` 고정 사본 (이전 저장소의 버전을 알아보게), V8→V9 경량 이전 + 테스트, "모든 관계 옵셔널" 테스트
- [x] 빌드 38 실기기: 실패 문구 사라짐, iCloud 연결 확인. CloudKit 운영(Production) 스키마 배포 완료 (2026-11-01, 기록 종류 13개)
- 사람 확인: 두 iPhone 사이 기록이 오가는지

## D33 — 꼬였을 때 쉽게 고치기 (2026-11-01 사람 요청)

- [x] 투약 고치기: 기록 탭 투약 줄을 길게 눌러 시각(30분 휠)·회차·부위를 한 화면에서 (`SiteEditSheet` 확장)
- [x] 남은 수 맞추기: 진료 탭 처방 카드·펜 현황에서 손에 남은 펜(회차)을 직접 맞춤, 기록은 그대로 전체 펜 수만 (`penCount(remaining:usedDoses:dosesPerPen:)` + 테스트)

## D32 — 투약일 Live Activity 끔 (2026-11-01 사람 결정 "실시간 현황은 필요 없음, 알림 정도만")

- [x] 잠금 화면·다이내믹 아일랜드 투약일 현황을 띄우지 않고 떠 있던 것은 끔 (`AppConfig.doseDayLiveActivityEnabled = false`, 코드는 남김). 투약 알림(예정 시각·미기록 리마인드·1시간 뒤 다시)은 그대로

## 사고 기록 — 2026-11-01 실기기 기록 삭제

- 원인: 개발(DEBUG) 빌드가 저장소를 못 열면 파일을 지우고 새로 만들었다(출시 전 스키마 정리용 코드). iCloud(CloudKit) 열기가 134060으로 실패하자, Xcode로 실기기에 실행한 개발 빌드가 사용자의 실제 기록을 지웠다
- 조치: 지우는 코드를 없애고 `Masense.store.backup-<시각>`으로 옮겨 두게 함 (빌드 34). 배포 빌드는 빌드 31부터 iCloud 실패 시 기기 안 저장소로 연다
- 복구: 화면에 남아 있던 투약 4회·진료 2회·받은 펜을 가져오기 파일로 만들어 사람에게 전달 (저장소에 올리지 않음, 개인 건강 기록). 체중·체성분·운동은 건강 앱에서 다시 읽힌다
- 남은 일: 134060의 정확한 원인(빌드 33 "오류 전체 복사")을 받아 iCloud 동기화 고치기

## N — 개선점 종합 (2026-10-29 사람 "전부 승인 진행", `docs/PROPOSAL_NEXT.md`)

- [x] N-B1 리포트: 최근 검사 칸이 있으면 물어볼 것·메모 줄을 줄여 한 장 유지 (`labLineBudget`, 테스트)
- [x] N-B2 오늘: 빠른 기록 줄에서 수분을 빼 마디 카드 습관 체크와 중복 제거
- [x] N-B3 스크린샷 경로 `history` (날짜 중심 기록 탭)
- [x] N-A TestFlight 자동 업로드 워크플로 (`testflight.yml`, 클라우드 관리 서명). **사람: App Store Connect API 키 → Secrets 3개 등록 (TESTFLIGHT.md 2-1)**
- [x] N-D 오늘 화면: 빠른 기록 "오늘 했음" 점, 지금 할 일 카드(컨디션·오늘 진료), 알아 두기 14일, 한눈에 줄 탭 이동, 끼니 점 탭
- [x] N-C 검사지: 단위 숫자 제외·쉼표 소수점·약어 별칭, 읽은 글자 미리 보기, 여러 장 안내. 음식: 한식 흔한 이름 매핑
- [x] N-F 진료 탭: 지난 검사 항목·단위 미리 채우기, 확대 뷰어, 진료 알림 스테퍼, 진료 다음 날 한마디(R20 N-F4), 그래프 점 선택
- [x] N-E 기록 탭: 월 보기(R23), 하루 카드 길게 눌러 고치기·지우기, 그날 메모(SchemaV7 `HabitCheck.note`), 범례 접기
- [x] N-G 마선생: 주제별 대답 추가, 깜빡임, 팝업 빈도 설정. N-H 접근성: 접근성 글자 크기 세로 배치·요일 숨김, 빠른 기록 VoiceOver 라벨, VoiceOver 때 팝업 유지. (G4 토스트 겹침은 실기기 확인)
- [x] N-I 데이터: iCloud 동기화 플래그(`iCloudSyncEnabled`, 기본 꺼짐)와 켜는 절차(TESTFLIGHT 7, **사람: Capability**), 검사지 사진 JPEG 내보내기, 마지막 내보내기·30일 안내

## M3 — 출시 준비 (1주)

- [ ] `COMPLIANCE.md` 6 출시 전 확인 전부 — 사람
- [x] 스크린샷 가이드·예시 데이터 (`docs/APP_STORE.md` 2, `SampleData` + `-seedSampleData`)
- [ ] 스토어 스크린샷 촬영 (약물명·용량 없음) — 사람
- [x] 스토어 스크린샷 합성 자동화: `[shots]` 실행이 6장을 캡션 넣어 1320x2868로 (`store-screenshots` 아티팩트, `scripts/make_store_screenshots.py`). 사람은 확인 후 업로드
- [x] Apple Watch 스토어 스크린샷 4장 자동 촬영 (`watch-screenshots`, 워치 DEBUG 예시 데이터). 기록 탭 종류별 보기 제목을 한 줄로 (큰 제목이 구분 버튼과 겹침)
- [x] 워치 고침: 컨디션 체크 강도가 `severity.0`처럼 키로 보이던 것(보간된 LocalizedStringKey), 첫 화면 목적지를 하나(`WatchRouter.destination`)로 모음 — `isPresented` 여러 개일 때 시뮬레이터에서 마지막 것만 열림. 실기기 확인 완료 (2026-12-08 사람 "워치테스트완료")
- [x] 스토어 설명 초안 (COMPLIANCE 4.5 방향, `docs/APP_STORE.md` 1)
- [x] 연령 등급 설문 — 2026-12-16 Claude가 Han 크롬에서 입력 (계산 13+, 18+로 재정의)
- [x] 심사 제출 — 2026-12-16 03:34 KST 1.0 (51) 제출, 수동 출시 (Han "직접 크롬에다 제출")

## 사람 확인 대기 (한곳에 모음)

코드는 아래 값이 정해지기 전에도 동작하도록 해 두었다. 정해지면 표시된 곳만 바꾸면 된다.

| # | 항목 | 바꿀 곳 | 정하기 전 동작 |
|---|---|---|---|
| 1 | ~~번들 ID~~ — **결정: `com.masense.app` (2026-10-22)**. 서명 팀도 지정됨 (2026-10-22) | Xcode Signing & Capabilities | 시뮬레이터·CI는 서명 없이 동작 |
| 2 | ~~인앱 구매 상품 ID~~ — **결정: `com.masense.pro` 유지 (2026-10-22)**. App Store Connect에 같은 ID로 비소모성 상품 생성 필요 | `StoreService.productID` | 상품을 못 불러오면 구매 버튼이 안 보임, 복원 버튼만 |
| 3 | ~~HealthKit 사용~~ — **결정: 사용 (2026-10-22), D3-a 반영** | `Config/Masense.entitlements`, `INFOPLIST_KEY_NSHealthShareUsageDescription`, `InfoPlist.xcstrings` | — |
| 4 | ~~처리방침 게시~~ — **결정: https://masense-privacy.vercel.app/ (Vercel), 시행 2026-10-30, 문의 이메일 기재 (2026-10-22)** | `AppConfig.privacyPolicyURL`, `docs/privacy/index.html` | — |
| 5 | ~~단백질 권고 범위 출처~~ — **결정: 표시 (2026-10-22), D3-d 반영.** 2025 공동 권고문(ACLM·ASN·OMA·TOS, Obesity 2025, doi:10.1002/oby.24336; AJCN 판 PMC12264624) "감량 중 1.2~1.6 g/kg/일" | `protein.source`, `protein.guide` | — |
| 6 | ~~감량 속도 출처~~ — **결정: CDC 주 0.5~1 kg 기준으로 표시 (2026-10-22), D3-c 반영** | `pace.notice`, `pace.source`, `PaceRules.weeklyChangeThresholdKg` | — |
| 7 | 맨몸 예시 루틴 문구 검토 | `Localizable.xcstrings`의 `exercise.routine.*` | 초안 그대로 표시 (일반 건강관리 정보 고지와 함께) |
| 8 | ~~리포트 기본 기간 저장~~ — **결정: 저장 (2026-10-22), D3-b 반영** | `UserSettings.reportDefaultPeriod`, SchemaV3 | — |
| 9 | ~~앱 이름~~ — **결정: 마선생 (2026-10-22)**. 아이콘 확정안 "네이비 유리 M"(2026-10-23). 남은 것: 부제 | 스토어 문구(부제), `INFOPLIST_KEY_CFBundleDisplayName`(이미 "마선생"), `scripts/make_app_icon.py` | 부제 없이 이름만 |
| 10 | 실기기 확인: VoiceOver, 최대 글자 크기, 12주 리포트 A4 한 장, 내보내기 → AirDrop·파일 앱 → 가져오기 왕복 | — | — |
| 11 | App Group 실기기 확인: Xcode Signing & Capabilities에서 App Groups `group.com.puertpoyo.masense`가 체크되어 있는지(빨간 표시면 새로고침), 업데이트 설치 후 이전 기록이 그대로 보이는지 | `Config/Masense.entitlements` | 그룹을 못 얻으면 앱 기본 경로를 그대로 써서 기록은 유지 |
| 12 | COMPLIANCE.md 6 출시 전 확인 (상표·명칭·가이드라인) | — | — |
| 13 | 위젯 실기기 확인 (D6): Signing & Capabilities에서 `MasenseWidgets` 타깃의 팀·App Groups `group.com.puertpoyo.masense` 체크, 홈·잠금화면에 위젯을 놓고 투약 기록 뒤 바로 바뀌는지, 예정일에 눌러 투약 기록 시트가 열리는지. 투약일에 앱을 열면 잠금화면·Dynamic Island에 Live Activity가 뜨고 기록하면 사라지는지 | `Config/MasenseWidgets.entitlements` | 그룹을 못 얻으면 위젯은 "처방을 입력하면…"만 보이고 앱은 그대로 |
| 14 | 알아 두기 문구 검토 (D9): WHO 근력 활동 한 줄("성인에게 주 2일 이상 주요 근육을 쓰는 근력 활동")과 출처 표기, 식품 g 안내와 식품의약품안전처 데이터베이스 언급, 진료 준비 항목 | `Localizable.xcstrings`의 `info.*` | 초안 그대로 표시 (일반 건강관리 정보 고지와 "의사와 상의하세요"와 함께) |
| 15 | D20 확인: 머리카락 빠짐 카드 문구와 출처(AAD "Hair shedding" 원문), 검사 항목 목록·기본 단위, 실기기에서 검사지 사진 글자 읽기·음식 사진 종류 짐작이 쓸 만한지, 카메라 권한 문구, 처리방침 Vercel 다시 배포 | `info.hairShedding.*`, `LabItem`, `FoodPhotoRules.keywords`, `docs/privacy/index.html` | 초안 그대로. 글자·음식을 못 읽으면 사용자가 직접 고른다 |

## 작업 분해 규칙

- 한 작업 = 한 PR 크기 (파일 5개 내외, 테스트 포함)
- `Rules/` 작업은 반드시 테스트 먼저
- 화면 작업은 `#Preview`에 in-memory 컨테이너 + 샘플 데이터
- 작업을 마치면 이 파일의 체크박스를 켜고, 새로 발견한 작업은 해당 마일스톤 끝에 추가

## 결정 로그

| 날짜 | 결정 | 근거 |
|---|---|---|
| 2026-10-13 | 서버 없음, 온디바이스 전용 | 건강 데이터 신뢰, 운영 부담 제거 |
| 2026-10-13 | 평생 구매 1종, 구독 없음 | 건강 앱 신뢰 |
| 2026-10-20 | 투약 간격을 `intervalDays`로 모델링, UI는 주 1회만 | v2 확장 대비, 스키마 변경 회피 |
| 2026-10-20 | `doseLabel`은 자유 메모, 앱이 해석 안 함 | 용량 판단 금지선 |
| 2026-10-20 | 빨강·초록 색 금지 | 판단하지 않는 원칙의 시각화 |
| 2026-10-22 | 인앱 구매 상품 ID `com.masense.pro` 유지 | 사람 결정. 비소모성 1종 구성 그대로 |
| 2026-10-22 | HealthKit 읽기 연동 사용 (체중·제지방량·운동) | 사람 결정. 쓰기는 하지 않음 |
| 2026-10-22 | 리포트 기본 기간을 설정에 저장 (SchemaV3, 경량 마이그레이션) | 사람 결정. 바뀐 모델은 이전 버전에 고정 사본 |
| 2026-10-22 | 감량 속도 안내 기준을 주 1%에서 주 1 kg(CDC 주 0.5~1 kg 상한)으로 | 사람 결정. % 기준은 확인 가능한 공식 출처가 없음 |
| 2026-10-22 | 단백질 권고 범위 1.2~1.6 g/kg 표시, 출처 2025 공동 권고문 | 사람 결정. 원문 문장 확인(검색 발췌, AJCN 판) |
| 2026-10-22 | 앱 아이콘 1차안 "겹친 유리 M"(막대 굵기 136) | 사람 선택. 의약품 상표 연상·주사기·알약 표현 제외 |
| 2026-10-23 | 앱 아이콘 확정안 "네이비 유리 M"(다크 네이비 바탕, 1차안 M × 1.28배, 유리 테두리 약간·조금 더 맑게·굴절 조금, 옵션 R2) | 사람 확정. 하이라이트 그림 요소는 뺌. 굵기 155안은 "볼륨은 1차안 정도"로 되돌림. 막대는 계속 단색(두 색 나눔·이음선 없음) |
| 2026-10-25 | 바디맵 여/남 그림 + 맑은 유리(시안 A). 그림은 건강 앱 성별을 따르고 없으면 남성, 설정에서 바꿈 | 사람 결정. 성별은 그림 고르기에만, UserDefaults에만 (스키마 변경 없음) |
| 2026-10-25 | 바디맵 실루엣을 머리부터 발까지 실제 비율로 다시 그림 (240×420, 배꼽 점) | 사람 요청과 참고 이미지. 체형 10단계 비교는 2.2·2.1-6으로 계속 제외 |
| 2026-10-25 | 톤 "따뜻한 기록 선생"(과정만 응원), 마선생 캐릭터(안경 선생님 + 체크리스트, 가운 없음), 앱 안에서만 | 사람 결정. 결과 칭찬·느낌표는 계속 없음. 의사처럼 보이면 포지션과 어긋나 가운·청진기 제외 |
| 2026-10-25 | 체중 디테일: Apple Health 체지방률 읽기(SchemaV5)·제지방량 표시·점 눌러 보기·마지막 기록 구간 | 사람 결정(4개 모두 선택). 판단 라벨(초과·높음·보통)·체형 단계 실루엣은 금지선으로 제외 |
| 2026-10-25 | 오늘 화면 아래에 맨몸 근력 예시 카드 (1-7) | 사람 요청("맨몸운동 리마인더는 페이지 아래 보이게"). 알림이 아니라 화면 카드, 하루 닫기, 저컨디션 날 숨김 |
| 2026-10-25 | 바디맵 실루엣을 곡선 한 줄 윤곽 + 유리 채움으로 (시안 A 선·B 유리·C 틴트 중 B) | 사람 요청("신체 이미지 너무 구리다"). 구역 위치·크기는 거의 그대로, 거울 보기 유지 |
| 2026-10-24 | 바디맵을 거울 보기로 (화면 왼쪽 = 본인 왼쪽) | 사람 요청. 자기 몸을 내려다보거나 거울로 볼 때와 같은 방향. 부위 데이터(`BodySite`)는 몸 기준이라 바뀌지 않음 |
| 2026-10-22 | 앱 이름 "마선생" 확정 | 사람 결정. 상표 등록 검색은 COMPLIANCE.md 6 출시 전 확인에 남김 |
| 2026-10-22 | 번들 ID `com.masense.app` (테스트 `com.masense.app.tests`) | 사람 결정. 앱스토어에 올린 뒤에는 바꿀 수 없다 |
| 2026-10-22 | 출시 전 스키마 재정리: V1~V3 이력을 접고 CloudKit 호환 규칙 + 처방 endDate를 담은 새 SchemaV1 | 사람 결정. 사용자 데이터 없음, 영구히 남을 옛 필드를 만들지 않으려고 |
| 2026-10-22 | 앱 버전(`MARKETING_VERSION`) 0.2 | 사람 결정. 빌드 번호(`CURRENT_PROJECT_VERSION`)는 1부터, TestFlight 업로드마다 올린다 |
| 2026-10-29 | 앱 버전 0.3 (빌드 15부터) | 사람 결정 "버전 0.1 올려 줘". D20·D21·D22·N 묶음이 들어간 베타 2차 |
| 2026-10-30 | 빌드는 Xcode 27.1(러너 `xcode-27`), iPhone 가로 방향 지원 | 사람 요청 "듀오 UI 최적화". iOS 26 SDK 빌드는 iPhone Duo 펼친 화면에서 호환 크기로 뜸 (Apple Tech Talk "Prepare your app for iPhone Duo") |
| 2026-10-22 | BMI는 숫자만 (구간 이름 없음), 키 입력은 설정에서 선택, SchemaV2 경량 이전 | 사람 결정. 판단어 금지(3.1)와 목표 체중 금지(2.1-3)를 지키면서 진료 때 참고할 숫자만 |
| 2026-10-22 | 투약 시 안내는 지난 부위·날짜 사실만, 바디맵에 부위별 마지막 날짜 | 사람 결정. R6 부위 추천 금지 유지 |
| 2026-10-22 | 시작 전환 화면 1초 | 사람 요청. 담담한 페이드만 |
| 2026-10-21 | `Prescription.scheduledTime`은 `scheduledHour`·`scheduledMinute` Int 2개로 저장, `DateComponents`는 계산 속성 | SwiftData Codable 저장 안정성 |
| 2026-10-21 | Xcode 16 폴더 동기화 그룹 + GitHub Actions macOS CI | Xcode 없는 환경(Claude Code 클라우드)에서도 파일 추가·검증 가능 |
| 2026-10-21 | 단위 테스트는 Swift Testing | iOS 17+/Xcode 16 기준, 선언적 `#expect` |
| 2026-10-21 | SwiftData 스토어를 App Group 컨테이너에 배치 | v2 위젯·Live Activity·Watch가 같은 스토어 공유, 이전 비용 회피 |
| 2026-10-21 | 스키마는 v1부터 CloudKit 호환 규칙 적용 (unique 금지, 기본값/옵셔널, 관계 옵셔널), 동기화는 꺼 둠 | 기기 교체·분실 대비, 나중에 스위치만 켜면 되게 |
| 2026-10-21 | 처방을 삭제하지 않고 startDate/endDate 체인으로 보관, 리포트 타임라인에 처방 전환 세로선 + doseLabel 표시 | 의사가 "언제 단계가 바뀌었나"를 바로 읽게. 라벨은 표시만, 해석 안 함 |
| 2026-10-21 | v1은 주 1회(7일) 전용. intervalDays 필드는 7 고정으로만 보유 | 매일·격주 주기는 컨디션 창·알림 64개 제한과 충돌, v2에서 R1·R4·R5 재설계 |
| 2026-10-21 | 내보내기·가져오기 JSON 스키마 확정 (formatVersion 1, 평탄화·ID 참조, HealthKit 샘플은 가져오기 제외) | 동기화 켜기 전 기기 교체 수단, 사용자 데이터 소유권 |
| 2026-12-09 | 1.0은 2027년 1월 첫 주 수동 출시, App Store 심사 제출 12/18 | 사람 결정 "출시 내년, 18일 제출". 연말 심사 지연을 피하고 새해 첫 주에 연다 |
| 2026-12-09 | 스토어 키워드에 "다이어트주사" 추가 | 사람 결정 (역제안 M4). 약물명이 아닌 일반어. 설명·부제·캡션에는 쓰지 않고 키워드에만 |
| 2026-12-09 | 치료 쉬는 중·끝냄 모드(역제안 C1)의 스키마 추가 허용 | 사람 결정. 쉬는 동안 투약 알림·누락 계산을 멈춘다. 운영 스키마는 추가만 |
| 2026-12-09 | 첫 리포트 무료·가격은 보류 | 사람 "유료는 일단 잘 모르겠다 보류" |
