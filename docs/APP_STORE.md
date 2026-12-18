# App Store 등록 — 설명 초안·스크린샷·심사 준비 (M3)

> 앱 이름은 **마선생**으로 확정했다 (2026-10-22). 홈 화면 표시 이름 `INFOPLIST_KEY_CFBundleDisplayName`과 같다. 부제는 "주 1회 주사 기록과 진료 전 리포트"로 정했고(2026-12-09), App Store Connect에서 이름이 이미 쓰이고 있지 않은지는 앱 생성 때 확인한다.
> 모든 문구는 COMPLIANCE.md 4.3·4.5를 따른다: 특정 약물명·용량·효과 약속 없음, 의학적 조언 없음을 명시.

## 1. 스토어 문구 초안

> 1.0 출시 문구 확정 (2026-12-09, A12·M4). Han이 "마케팅 극대화를 위한 것 전부 적용, 자율 해석"으로 맡겼다. 채널 계획은 `MARKETING.md`. 아래 값이 7절 붙여 넣기 안내문과 같아야 한다

### 부제 (30자 이내, 확정 2026-12-09)

```
주 1회 주사 기록과 진료 전 리포트
```

- 20자. "주사"를 부제에 넣어 검색에 걸리게 했다 (이름·부제 단어는 키워드와 함께 색인되므로 키워드에서 같은 단어를 아낄 수 있다)

### 프로모션 텍스트 (170자 이내, 심사 없이 언제든 바꿀 수 있음)

```
처방은 의사가, 기록은 마선생이. 투약 날짜와 부위, 투약 후 컨디션, 체중을 담담하게 기록하고 진료 전에 한 장의 리포트로 정리합니다. 회원가입 없이, 기록은 내 기기와 내 iCloud에만 둡니다.
```

- 111자. 출시 주에 바꿔 쓸 안: `처방은 의사가, 기록은 마선생이. 새해 첫 진료부터 투약 날짜와 부위, 투약 후 컨디션, 체중을 한 장의 리포트로 정리해 가져가세요. 회원가입 없이, 기록은 내 기기와 내 iCloud에만 둡니다.`

### 설명 (4,000자 이내)

```
처방은 의사가, 기록은 마선생이.

주 1회 주사 치료를 받고 계신가요? 마선생은 투약 날짜와 부위, 투약 후 컨디션, 체중을 담담하게 기록하고, 진료 전에 A4 한 장의 리포트로 정리합니다. 진료실에서 "지난 몇 주 어땠어요?"라는 질문에 기억 대신 기록으로 답할 수 있습니다.

투약
- 투약일 알림과 다음 투약까지 카운트다운
- 주사 부위 기록 (바디맵에 최근 사용 부위와 날짜 표시)
- 늦거나 일찍 맞은 날, 빠진 기록도 나중에 채우기

컨디션과 생활
- 투약 후 24·48시간 컨디션 체크 (증상과 강도를 기록만 합니다)
- Apple 건강 앱의 체중·체지방률·제지방량·운동·잠·걸음 수·물 섭취 읽기, 또는 체중 직접 입력
- 단백질과 근력운동 기록 (사진으로 반찬 종류를 짐작해 기록을 돕습니다)

진료
- 진료 전 리포트 PDF (A4 한 장, 영어로도 만들 수 있습니다)
- 진료 기록, 검사 결과 숫자, 진료 때 물어볼 것 메모

어디서나
- 홈 화면·잠금 화면 위젯에서 바로 투약 기록
- Siri와 단축어: "마선생 투약 기록", "마선생 다음 투약 언제"
- Apple Watch에서 다음 투약 확인, 투약·컨디션 기록, 시계 화면 컴플리케이션
- 내 iPhone 여러 대와 Apple Watch가 본인 iCloud로 같은 기록을 봅니다

마선생은 기록하고 정리할 뿐 판단하지 않습니다. 점수, 랭킹, 칼로리 목표, 목표 체중이 없습니다.
마선생은 의학적 조언이나 진단, 치료를 하지 않습니다. 처방과 치료 결정은 담당 의사에게 있습니다.
의사의 처방을 받은 만 19세 이상 성인을 위한 기록 도구입니다.

기록은 이 기기와 본인 iCloud에만 저장되며 운영자 서버로 전송되지 않습니다. Apple 건강 앱에서 읽은 데이터는 이 기기에만 둡니다. 회원가입이 없고, 분석·광고 도구를 쓰지 않습니다.

모든 기능을 무료로 쓸 수 있습니다.
```

- 마지막 문단(가격, 2026-12-15 위 블록에 반영): D56(2026-12-14 사람 결정 "1.0은 리포트 무료")에 따라 `모든 기능을 무료로 쓸 수 있습니다.`를 맨 끝에 붙인다
  - 1.1에서 유료로 바꿀 때 쓸 문장(기록용): `기록·알림·컨디션 체크는 모두 무료입니다. 리포트 PDF 내보내기와 리포트 테마는 한 번 구매로 쓸 수 있습니다.`
- 키워드에 넣은 "다이어트주사"는 설명에 쓰지 않는다 (약 홍보로 읽힐 수 있는 표현은 검색어에만, 2026-12-09 Han 승인 범위)

### 키워드 (100자 이내, 쉼표 구분, 약물명 금지)

```
다이어트주사,비만치료,주사부위,펜주사,주사기록,투약기록,투약알림,주사알림,부작용기록,컨디션기록,체중기록,단백질,근력운동,진료기록,진료준비,주1회,애플워치
```

- 85자. 2026-12-09 Han 승인으로 "다이어트주사"를 넣었다 (M4). "비만치료·주사부위·펜주사"는 시험 키워드
- 출시 2주 뒤 App Store Connect 분석의 "검색으로 유입"을 보고, 노출이 거의 없는 단어(예: 애플워치, 주1회)를 다른 후보(위젯, 기록앱, 건강기록, 감량기록)로 바꾼다. 키워드는 새 버전 제출 때만 바뀐다
- 쓰지 않는 단어: 약 이름·상표, 경쟁 앱 이름, "살빠지는", "급속" 같은 효과 표현

### 이번 버전의 새로운 기능 (0.6, 오픈 베타)

```
- 늦거나 일찍 맞은 날 기록에서 "다음부터 이 요일로"를 바로 고를 수 있습니다. 오늘 화면 예정 시간에서 요일·시각도 바꿀 수 있습니다.
- 지난 투약은 오늘 화면과 기록 탭에서 눌러서 바로 고칩니다. 날짜까지 바꿀 수 있습니다.
- 마선생이 진료 일정, 물어볼 것, 반복해서 적은 증상, 남은 펜을 보고 알맞은 때 할 일을 알려 드립니다.
- 건강 앱의 잠을 투약 후 며칠째별로 모아 보는 잠 흐름이 생겼습니다.
- 몸 추이 그래프가 최근 값을 크게, 눈금과 숫자를 함께 보여 줍니다.
- 사진 확인이 반찬 여럿과 포장 글자, 영양성분표까지 봅니다.
- 마선생 말투를 순한맛·매운맛으로 고를 수 있습니다.
```

### 이번 버전의 새로운 기능 (0.8, 오픈 베타)

```
- 투약일에는 홈 화면 위젯에서 바로 기록할 수 있습니다. 부위는 나중에 앱에서 넣습니다.
- Siri와 단축어로 "마선생 투약 기록", "마선생 다음 투약 언제"를 쓸 수 있습니다.
- Apple Watch에서 투약 후 컨디션을 기록할 수 있습니다.
- Apple Watch 시계 화면에 다음 투약까지 남은 날을 둘 수 있습니다.
```

### 이번 버전의 새로운 기능 (0.9, 오픈 베타)

```
- 위젯·Siri로 부위 없이 넣은 기록은 오늘 화면에서 바로 부위를 넣을 수 있습니다.
- 위젯에서 기록한 뒤 10분 동안 되돌릴 수 있습니다. 잠금 화면 위젯에서도 기록할 수 있습니다.
- 한 주가 끝나는 저녁에 그 주 기록을 숫자로 한 줄 알려 드립니다.
- 기록 탭 하루 카드에 건강 앱의 걸음 수와 물 섭취가 숫자로 보입니다.
- 마선생 말투 설정이 내 기기끼리 맞춰집니다.
- Apple Watch에서도 Siri로 투약을 기록하고, 시계 화면이 스스로 새로 고쳐집니다.
```

### 이번 버전의 새로운 기능 (1.0)

```
마선생 1.0입니다. 베타에 함께해 주신 분들께 감사드립니다.

- 주 1회 투약 알림, 주사 부위 기록, 투약 후 컨디션 체크
- 체중·단백질·근력운동 기록과 Apple 건강 앱 읽기
- 진료 전 리포트 한 장 (한국어·영어)
- 위젯, Siri와 단축어, Apple Watch에서 바로 기록

베타에서 쓰시던 기록은 그대로 이어집니다.
```

- 1.0은 App Store에 처음 내는 버전이라 App Store Connect에 이 칸이 아예 없다 (첫 버전에는 "이번 버전의 새로운 기능"을 받지 않는다). 1.0.1부터 쓴다. TestFlight 베타 테스터에게는 "테스트할 내용"(`docs/asc/what-to-test.txt`)으로 전한다

## 2. 스크린샷

> 초안 자동 촬영: 커밋 메시지에 `[shots]`를 넣거나 Actions에서 "Screenshots"를 수동 실행하면 macOS 러너가 예시 데이터로 화면별 스크린샷을 찍어 아티팩트 `screenshots`로 올린다 (`.github/workflows/screenshots.yml`, DEBUG 실행 인자 `-route`, `ScreenshotRoute`). 스토어용 최종본은 기기 크기별 규격에 맞춰 사람이 고른다
>
> 스토어용 합성 (2026-12-07): 같은 실행이 아래 표의 6장을 골라 캡션을 얹고 6.9인치 규격 1320x2868 PNG로 만들어 아티팩트 `store-screenshots`로 올린다 (`scripts/make_store_screenshots.py`). 시뮬레이터는 Pro Max를 먼저 고르고, 스토어용은 마선생 팝업을 끈 채(`-coach.frequency off`) 따로 찍는다. 캡션을 바꾸면 이 표와 스크립트의 `SHOTS`를 함께 바꾼다. App Store Connect의 iPhone 6.9인치 칸에 순서대로 올리면 작은 기기는 자동으로 줄여 쓴다. 워치 앱이 있으므로 Apple Watch 스크린샷도 필요하다: 같은 실행이 워치 시뮬레이터(Ultra 우선)에서 첫 화면·투약 기록·컨디션 체크·마선생 묻기 4장을 찍어 아티팩트 `watch-screenshots`로 올린다 (캡션 없음, 워치 DEBUG `-seedSampleData -route watch.*`, `MasenseWatch/WatchSampleData.swift`). 워치 크기는 한 가지만 올리면 된다
>
> App Store Connect에 올리기 (2026-12-09 사람 요청 "올려줘"): Actions의 "ASC screenshots"(`asc-screenshots.yml`)를 수동 실행하면 가장 최근 성공한 Screenshots 실행의 두 아티팩트를 받아, 제출 전 iOS 버전(없으면 입력한 버전을 새로 만듦)의 한국어 현지화 iPhone 6.9인치 칸(`APP_IPHONE_67`)과 Apple Watch Ultra 칸(`APP_WATCH_ULTRA`)에 있던 것을 지우고 순서대로 올린다 (`scripts/asc_screenshots.py`, TestFlight와 같은 API 키)

예시 데이터로 찍는다: Xcode > Product > Scheme > Edit Scheme > Run > Arguments에 `-seedSampleData`를 넣고, **앱을 지운 뒤** 시뮬레이터에서 실행한다 (빈 저장소일 때만 채운다). 예시 데이터에는 약물명·용량 수치·메모가 없다 (`Masense/App/SampleData.swift`).

| 순서 | 화면 | 보여 줄 것 | 캡션 초안 |
|---|---|---|---|
| 1 | 오늘 | 카운트다운(D-1), 체중 카드, 오늘의 마디, 진료 카드 | 다음 투약까지, 한눈에 |
| 2 | 투약 기록 | 바디맵(최근 부위 날짜), 회차 | 어느 부위에 맞았는지 기록 |
| 3 | 컨디션 체크 | 증상 칩과 강도 | 투약 후 24·48시간 컨디션 |
| 4 | 기록 탭 | 투약 목록(누락 마디 점선) | 빠진 기록도 나중에 채우기 |
| 5 | 리포트 | A4 미리보기 | 진료 전 리포트 한 장 |
| 6 | 단백질 기록 | 끼니·식품 칩 | 단백질과 근력운동도 함께 |

확인할 것 (COMPLIANCE.md 6):
- [ ] 약물명·상표·용량 수치가 화면에 없다 (처방 메모는 비워 둔다)
- [ ] 캡션에 효과 약속·감량 수치 강조가 없다
  - 리포트 화면(5번)의 체중 그래프·변화 숫자는 캡션 없이 화면 그대로 둔다 (2026-12-08 사람 결정 "그래도 써도 됨")
- [ ] 다크 모드(앱 고정) 상태로 찍는다

## 3. 앱 개인정보 보호 (App Store Connect "App Privacy")

- 데이터 수집: **수집하지 않음 (Data Not Collected)**. 서버·분석·광고 SDK 없음
- 개인정보 처리방침 URL: `https://masense-privacy.vercel.app/` (`AppConfig.privacyPolicyURL`과 같게). 원본은 `docs/privacy/index.html`, 시행 2026-12-09본을 `npx vercel --prod`로 재배포한 뒤 입력
- 지원 URL (필수): `https://masense-privacy.vercel.app/app` (소개 페이지, 바닥에 "문의" 메일 링크). 마케팅 URL(선택)도 같은 주소
- 건강 앱(HealthKit)에서 읽는 값, 카메라 사진(기기 안에서 글자·반찬 읽기, 식사 사진 저장 안 함), 기기 안 언어 모델(마선생 묻기 분류) 모두 기기 밖으로 나가지 않으므로 "수집"이 아니다. iCloud 비공개 DB는 개발자가 접근할 수 없으므로 역시 수집이 아니다 (Apple 정의: 개발자나 제3자가 접근할 수 있게 기기 밖으로 보내는 것)

## 4. 연령 등급

- 2025-07부터 등급이 4+·9+·13+·16+·18+ 다섯 단계이고, 설문에 "의료 또는 건강 주제" 같은 새 질문이 있다 (2026-01-31부터 답하지 않으면 제출이 막힘)
- 설문에서 의료/치료 정보 항목은 COMPLIANCE.md 4.1 방향(드문/경미한 의료/치료 정보)으로 답하고, 계산된 등급을 따른다
- 권장(2026-12-15): 설문 끝의 "연령 등급 재정의"로 **18+**를 고른다. 앱이 온보딩에서 만 19세 이상 성인만 쓰도록 고지하므로 스토어 등급도 맞춘다 (등급은 올릴 수만 있고 내릴 수는 없다)
- 앱 자체 고지: 온보딩에서 "의사의 처방을 받은 만 19세 이상 성인" 확인

## 5. 심사 메모 (App Review Information > Notes)

```
This app is a personal record-keeping tool for adults with a doctor's prescription for a once-weekly injection. It records dose dates, injection sites, post-dose symptoms, and weight, and summarizes them in a one-page PDF to show the doctor.

- It gives no medical advice, diagnosis, dosage recommendation, or treatment suggestions. All health guidance ends with "consult your doctor".
- No account, no server, no analytics or ad SDKs. Records the user enters are stored on the device and in the user's private iCloud database (CloudKit) so their own devices stay in sync. The developer cannot access them.
- HealthKit is read-only (body mass, body fat percentage, lean body mass, biological sex for the body map figure, workouts, sleep, step count, water intake) and is used only to show the user's own records and report. HealthKit data stays on the device and is not stored in iCloud. Nothing is written to HealthKit or shared with third parties.
- Where HealthKit is identified in the app (guideline 2.5.1): onboarding page 4 "알림과 Apple 건강" explains that the app reads Apple Health (HealthKit) data and lists each data type, next to the "Apple 건강 연동" button. Settings > "Apple 건강" section shows the connection status and the same list of data types read from HealthKit. Records from HealthKit are labeled "Apple 건강" in the Records tab and the report.
- Camera (optional): reads text from a lab result sheet or guesses food types from a meal photo, on the device with the Vision framework. Meal photos are not saved.
- Coach chat (the face button on the Today tab): when the user types a question, an on-device Apple Foundation Models session only sorts the typed question into a fixed topic; every reply is pre-written text in the app. Questions about medicine, dose, prescription, or worrying symptoms always get "Please ask your doctor". Nothing leaves the device.
- Apple Watch app: shows the next scheduled day, logs a dose record and a post-dose condition check, and shows a short coach line. It shares records with the iPhone app through the user's private iCloud database only.
- In-app purchase: No in-app purchases in this version. All features, including report PDF export and report themes, are free.

To try it: complete onboarding (role notice, age confirmation, prescription), then use "투약 기록" on the Today tab, and open Records > Report. Onboarding can be completed without entering a prescription.
```

## 6. 제출 전 체크리스트

- [ ] COMPLIANCE.md 6 출시 전 확인 전부 (상표 검색, 명칭 검토, 가이드라인 재확인, 처리방침 게시, 출처 링크, 베타 안내문, 스크린샷)
- [ ] `python3 scripts/compliance_check.py` 통과 (CI "금지선 점검" 녹색)
- [ ] 인앱 구매 상품 등록·심사 제출 (스크린샷 포함), 상품 ID = `StoreService.productID` — D56: 1.0은 등록하지 않음, 1.1에서
- [x] HealthKit capability와 `NSHealthShareUsageDescription` 추가 (D3-a)
- [ ] 스토어 설명에 HealthKit 사용 명시, 앱 개인정보 보호 항목에 건강·피트니스 데이터(기기 밖으로 수집 안 함) 확인
- [ ] 앱 아이콘 1024×1024 확정 (확정안 "네이비 유리 M" 적용됨, DESIGN_SYSTEM.md 6)
- [ ] 오픈 베타(TESTFLIGHT.md 6) 최소 4주(2026-11-09 사람 결정 "베타 기간을 좀 더 두자"), 치명적 문제 없음, 피드백 반영. 끝나는 날은 피드백을 보고 정함
- [x] 연령 등급 설문, 앱 개인정보 보호 항목, 심사 메모 입력 (2026-12-16)

### 2026-12-16 App Store Connect 입력 기록 (Han "전부 진행", "직접 크롬에다 제출")

- 1.0 페이지: 프로모션 텍스트·설명·키워드는 1절, 지원·마케팅 URL `https://masense-privacy.vercel.app/app`, 저작권 `2026 Hanpark`, 로그인 필요 끔, 심사 연락처(박종한), 심사 메모 5절, 빌드 1.0 (51), 출시는 2027-01-05 7:00 KST 예약 자동 출시 (2026-12-16 Han 결정, 처음엔 수동)
- 앱 정보: 부제 1절, 카테고리 건강 및 피트니스 / 의료, 콘텐츠 권한 "타사 콘텐츠 없음", 연령 등급(앱 내 제어·제공 기능 전부 없음, 의료 또는 치료 정보 "드문", 건강 또는 웰빙 주제 "예", 나머지 없음 → 계산 13+, 18+로 재정의)
- 개인정보: 처리방침 URL `https://masense-privacy.vercel.app/`, "데이터를 수집하지 않음" 게시
- 가격 무료($0), 판매 국가 **대한민국만** (EU 거래자 신고·중국 보안 평가·AIGC 신고 대상에서 빠짐. 다른 나라는 나중에 추가), Apple Silicon Mac·Vision Pro 배포 끔 (HealthKit이 없는 환경)
- 앱 규정 준수: 규제 대상 의료 기기 "아니요"
- 2026-12-16 03:34 KST 심사 제출. 같은 시각 피처링 요청 "Masense 1.0 launch (Korea)" 제출 (앱 출시, 2027-01-05, 대한민국, iPhone·watchOS)
- 2026-12-17 심사 지적 (1.0 (51), iPad Air 11 M3): 가이드라인 2.5.1, HealthKit 기능을 앱 화면에서 분명히 밝히지 않음. 대응 1.0 (52): 온보딩 4쪽 제목 "알림과 Apple 건강"과 HealthKit에서 읽는 항목 안내, 설정 섹션 이름 "Apple 건강"과 같은 안내 푸터, 기록·첫걸음 문구의 "건강 앱"을 "Apple 건강"으로 통일. 심사 메모에 위치 안내 한 줄 추가 (5절)
- 2026-12-18 18:2x KST 1.0 (52) 재제출 (Han "API로 제출"): Actions "ASC submit"(scripts/asc_submit.py)로 빌드 52 붙이기, 심사 메모 갱신, 반려 항목 해결 표시 뒤 제출 → WAITING_FOR_REVIEW. 심사팀 답장은 달지 않고 메모로 갈음 (Han 결정). 예약 출시 2027-01-05 7:00 KST 그대로

## 7. 배포 페이지 채우기 — 다른 채팅방에 붙여 넣는 안내문 (2026-11-12 사람 요청)

App Store Connect 배포 탭(`https://appstoreconnect.apple.com/apps/6826698144/distribution/ios/version/inflight`)을 브라우저에 연결한 채팅방에 그대로 붙여 넣는다. 문구는 위 1·5절과 같게 유지한다. 채우기까지만 하고 심사 제출은 하지 않는다 (오픈 베타 최소 4주 뒤, 2026년 말 목표).

```
App Store Connect에서 iOS 앱 "마선생"의 1.0 버전 배포 페이지를 채우는 일을 도와줘.
페이지: https://appstoreconnect.apple.com/apps/6826698144/distribution/ios/version/inflight

[이 앱]
주 1회 주사 치료를 받는 성인이 투약 날짜·부위, 투약 후 컨디션, 체중을 기록하고 진료 전 리포트 한 장으로 정리하는 iOS 기록 앱. 의학적 조언·판단을 하지 않는다. 1.0은 모든 기능 무료(인앱 구매 없음), 2026-12-18 심사 제출, 2027-01-05 출시 예정이다.

[꼭 지킬 것]
1. 채우고 "저장"까지만 한다. "심사에 추가", "심사 제출", 가격 변경, 앱 삭제, 빌드 제거는 누르지 않는다. 필요해 보이면 멈추고 나에게 묻는다.
2. 어떤 칸에도 의약품 상표명, 약 이름, 용량 수치, 효과·감량 약속을 넣지 않는다. 느낌표와 이모지도 넣지 않는다.
3. 아래에 없는 값(지원 URL, 저작권, 연락처 이름·전화·이메일, 카테고리, 가격)은 지어내지 말고 나에게 묻는다.
4. 칸을 하나 채울 때마다 무엇을 넣었는지 한 줄로 알려 주고, 글자 수 제한에 걸리면 줄이지 말고 나에게 보여 준다.
5. 로그인·2단계 인증·결제 화면이 나오면 멈추고 내가 직접 한다.

[먼저 할 일]
페이지를 읽고, 지금 비어 있는 칸과 이미 채워진 칸을 표로 정리해 보여 줘. 그다음 아래 값으로 빈칸을 채운다. 이미 채워진 값이 아래와 다르면 바꾸기 전에 묻는다.

[부제]
주 1회 주사 기록과 진료 전 리포트

[프로모션 텍스트]
처방은 의사가, 기록은 마선생이. 투약 날짜와 부위, 투약 후 컨디션, 체중을 담담하게 기록하고 진료 전에 한 장의 리포트로 정리합니다. 회원가입 없이, 기록은 내 기기와 내 iCloud에만 둡니다.

[설명]
처방은 의사가, 기록은 마선생이.

주 1회 주사 치료를 받고 계신가요? 마선생은 투약 날짜와 부위, 투약 후 컨디션, 체중을 담담하게 기록하고, 진료 전에 A4 한 장의 리포트로 정리합니다. 진료실에서 "지난 몇 주 어땠어요?"라는 질문에 기억 대신 기록으로 답할 수 있습니다.

투약
- 투약일 알림과 다음 투약까지 카운트다운
- 주사 부위 기록 (바디맵에 최근 사용 부위와 날짜 표시)
- 늦거나 일찍 맞은 날, 빠진 기록도 나중에 채우기

컨디션과 생활
- 투약 후 24·48시간 컨디션 체크 (증상과 강도를 기록만 합니다)
- Apple 건강 앱의 체중·체지방률·제지방량·운동·잠·걸음 수·물 섭취 읽기, 또는 체중 직접 입력
- 단백질과 근력운동 기록 (사진으로 반찬 종류를 짐작해 기록을 돕습니다)

진료
- 진료 전 리포트 PDF (A4 한 장, 영어로도 만들 수 있습니다)
- 진료 기록, 검사 결과 숫자, 진료 때 물어볼 것 메모

어디서나
- 홈 화면·잠금 화면 위젯에서 바로 투약 기록
- Siri와 단축어: "마선생 투약 기록", "마선생 다음 투약 언제"
- Apple Watch에서 다음 투약 확인, 투약·컨디션 기록, 시계 화면 컴플리케이션
- 내 iPhone 여러 대와 Apple Watch가 본인 iCloud로 같은 기록을 봅니다

마선생은 기록하고 정리할 뿐 판단하지 않습니다. 점수, 랭킹, 칼로리 목표, 목표 체중이 없습니다.
마선생은 의학적 조언이나 진단, 치료를 하지 않습니다. 처방과 치료 결정은 담당 의사에게 있습니다.
의사의 처방을 받은 만 19세 이상 성인을 위한 기록 도구입니다.

기록은 이 기기와 본인 iCloud에만 저장되며 운영자 서버로 전송되지 않습니다. Apple 건강 앱에서 읽은 데이터는 이 기기에만 둡니다. 회원가입이 없고, 분석·광고 도구를 쓰지 않습니다.

모든 기능을 무료로 쓸 수 있습니다.

[키워드]
다이어트주사,비만치료,주사부위,펜주사,주사기록,투약기록,투약알림,주사알림,부작용기록,컨디션기록,체중기록,단백질,근력운동,진료기록,진료준비,주1회,애플워치

[이번 버전의 새로운 기능] (칸이 보이면)
마선생 1.0입니다. 베타에 함께해 주신 분들께 감사드립니다.

- 주 1회 투약 알림, 주사 부위 기록, 투약 후 컨디션 체크
- 체중·단백질·근력운동 기록과 Apple 건강 앱 읽기
- 진료 전 리포트 한 장 (한국어·영어)
- 위젯, Siri와 단축어, Apple Watch에서 바로 기록

베타에서 쓰시던 기록은 그대로 이어집니다.

[개인정보 처리방침 URL] (앱 정보 또는 앱이 수집하는 개인정보 페이지)
https://masense-privacy.vercel.app/

[앱 심사 정보]
- 로그인 필요: 아니요 (계정이 없는 앱)
- 연락처 이름·전화·이메일: 나에게 묻기
- 메모:
This app is a personal record-keeping tool for adults with a doctor's prescription for a once-weekly injection. It records dose dates, injection sites, post-dose symptoms, and weight, and summarizes them in a one-page PDF to show the doctor.

- It gives no medical advice, diagnosis, dosage recommendation, or treatment suggestions. All health guidance ends with "consult your doctor".
- No account, no server, no analytics or ad SDKs. Records the user enters are stored on the device and in the user's private iCloud database (CloudKit) so their own devices stay in sync. The developer cannot access them.
- HealthKit is read-only (body mass, body fat percentage, lean body mass, biological sex for the body map figure, workouts, sleep, step count, water intake) and is used only to show the user's own records and report. HealthKit data stays on the device and is not stored in iCloud. Nothing is written to HealthKit or shared with third parties.
- Where HealthKit is identified in the app (guideline 2.5.1): onboarding page 4 "알림과 Apple 건강" explains that the app reads Apple Health (HealthKit) data and lists each data type, next to the "Apple 건강 연동" button. Settings > "Apple 건강" section shows the connection status and the same list of data types read from HealthKit. Records from HealthKit are labeled "Apple 건강" in the Records tab and the report.
- Camera (optional): reads text from a lab result sheet or guesses food types from a meal photo, on the device with the Vision framework. Meal photos are not saved.
- Coach chat (the face button on the Today tab): when the user types a question, an on-device Apple Foundation Models session only sorts the typed question into a fixed topic; every reply is pre-written text in the app. Questions about medicine, dose, prescription, or worrying symptoms always get "Please ask your doctor". Nothing leaves the device.
- Apple Watch app: shows the next scheduled day, logs a dose record and a post-dose condition check, and shows a short coach line. It shares records with the iPhone app through the user's private iCloud database only.
- In-app purchase: No in-app purchases in this version. All features, including report PDF export and report themes, are free.

To try it: complete onboarding (role notice, age confirmation, prescription), then use "투약 기록" on the Today tab, and open Records > Report. Onboarding can be completed without entering a prescription.

[버전 출시]
"수동으로 이 버전 출시"를 고른다.

[지금은 채우지 않고 남겨 둘 것 — 건드리지 말고 목록으로만 알려 줘]
- 스크린샷: Actions "ASC screenshots"로 올린다 (2절). 이 안내문으로는 건드리지 않는다
- 빌드 선택: 출시 후보 빌드가 정해지면 내가 고른다
- 인앱 구매: 1.0에는 등록하지 않는다 (D56, 1.1에서 com.masense.pro). 인앱 구매 칸은 비워 둔다
- 연령 등급 설문(18+로 재정의 예정, 4절), 앱이 수집하는 개인정보("데이터를 수집하지 않음"), 카테고리(추천: 주 건강 및 피트니스, 부 의료. Han 확인 전), 가격(무료): 해당 화면으로 가기 전에 나에게 확인

[지원 URL]
https://masense-privacy.vercel.app/app

[끝나면]
채운 칸, 남은 칸, 내가 정해 줘야 할 것을 표로 정리해 줘. 심사 제출 버튼은 누르지 않는다.
```
