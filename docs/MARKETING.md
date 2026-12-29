# MARKETING — 1.0 출시 마케팅 (M1~M6)

> 2026-12-09 Han 요청 "마케팅 극대화를 하기 위한 거 전부 적용, 자주적으로 해석해도 됨". 역제안 문서(https://claude.ai/artifact/9qDTruBDMXmyxJm1EFtzRT)의 마케팅 M1~M6과 A12(스토어 문구)를 이 문서 하나로 모았다. 심사 제출 12/18, 수동 출시 1/2~1/5.
> 가장 큰 제약: 사람들이 실제로 검색하는 약 이름을 어디에도 쓸 수 없다. 그래서 스토어 검색보다 **스토어 밖에서 데려오는 길**(의원, SNS 정보 글, 메이커 커뮤니티)에 힘을 싣는다.

## 0. Han이 직접 할 일 (날짜순)

| 언제 | 할 일 | 자료 |
|---|---|---|
| 12/10~12/12 | 소개 페이지 배포: Mac에서 `git pull origin main` 뒤 `cd ~/Developer/Ma-Sense/docs/privacy && npx vercel --prod` (처리방침과 같은 절차, 프로젝트 `masense-privacy`). https://masense-privacy.vercel.app/app 확인 | 3절 |
| 12/10~12/12 | App Store Connect > 분석 > 획득 > 캠페인 > + 로 링크 하나 만들기(이름 `landing`). 생성된 링크의 `pt=` 숫자를 Claude에게 알려 주면 소개 페이지·캠페인 표에 넣는다 | 7절 |
| 12/10~12/17 | 스토어 문구 입력: `APP_STORE.md` 7절 안내문을 브라우저 연결된 채팅방에 붙여 넣기 (부제·프로모션·설명·키워드·새로운 기능). 가격 문단은 결제 결정 뒤 | `APP_STORE.md` 1, 7 |
| **12/15까지** (2026-12-16 제출함) | **피처링 추천 제출**: App Store Connect > 앱 > 피처링 > 추천(Nominations) > +. 출시 3주 전까지 내야 검토 대상이 된다 | 6.2절 |
| 12/18 | 심사 제출, "수동으로 이 버전 출시" | `APP_STORE.md` 6 |
| 12/22, 12/29 저녁 | 출시 예고 글 2편 게시 (스레드·인스타·블로그) + 숏폼 `clinic`·`privacy` (릴스·쇼츠) | `marketing/POSTS.md` t1·t2, `marketing/SHORTS.md` |
| 출시일 | ① App Store에서 "출시" ② 소개 페이지 출시일 확인(3절) ③ 출시 글 게시 ④ 베타 테스터 안내 ⑤ 디스콰이엇·긱뉴스 글 | 6절 |
| 출시 주 | 의원 키트 인쇄·전달 (다니는 의원부터) | 4절 |
| 1/13부터 매주 화요일 | 정보 글 1편 게시 (7편 준비됨) | 5절 |
| 1/9~1/30 매주 금요일 | 숏폼 1편 게시 (`-after` 4편) | `marketing/SHORTS.md` 2절 |
| 출시 2주 뒤 | 분석 확인: 캠페인별 첫 다운로드, 검색 유입 키워드 → 키워드 교체는 1.1 제출 때 | 8절 |

자료 파일(PDF·PNG)은 프로젝트 파일 `marketing/` 폴더에 있다. 원본(HTML·원고)은 이 저장소 `docs/marketing/`.

## 1. 원칙 (COMPLIANCE.md를 마케팅에 옮긴 것)

1. 약 이름·상표·성분명을 어디에도 쓰지 않는다 (글, 해시태그, 이미지, 댓글, 프로필). "주 1회 주사 치료"로 부른다
2. 효과·감량 수치·전후 비교를 쓰지 않는다. 체중 그래프를 "성공"처럼 보이게 자르지 않는다
3. 증상 해석·대처법을 말하지 않는다. 건강 정보는 출처를 달고 "의사와 상의하세요"로 끝낸다
4. 약값, 구매처, 해외 구매, 처방받기 쉬운 곳 이야기에 답하지 않는다 (댓글·DM 포함). 답이 필요하면 "처방과 구매는 의료진과 상의하세요"
5. 의원에 대가(돈, 무료 구매 코드 대량 제공, 환자 소개 보상)를 주지 않는다. 환자 유인으로 읽힐 수 있다
6. 리뷰를 보상과 바꾸지 않는다 (App Store 심사 지침 위반). 부탁은 "솔직한 한 줄"까지
7. 카페·커뮤니티에 사용자인 척 홍보 글·댓글을 쓰지 않는다. 메이커로서 쓴 글임을 밝힌다
8. 느낌표·이모지 없음, 존댓말. 가격은 결제 결정 전이라 말하지 않는다

글을 고친 뒤 `python3 scripts/marketing_posts.py check`(금지 표현)와 `python3 scripts/compliance_check.py`(약 이름, `docs/` 전체)를 돌린다.

## 2. 스토어 (M4, A12)

- 확정 문구: `APP_STORE.md` 1절 (부제 "주 1회 주사 기록과 진료 전 리포트", 설명에 위젯·Siri·워치, 1.0 새로운 기능, 키워드에 "다이어트주사·비만치료·주사부위·펜주사")
- 스크린샷: 6장 + 워치 4장 (`APP_STORE.md` 2절, Actions "ASC screenshots")
- 출시 뒤 더 할 것
  - **맞춤 제품 페이지**(Custom Product Page) 1개: "의원에서 오신 분"용. 리포트 스크린샷을 첫 장으로, 프로모션 텍스트 "진료 전 리포트 한 장". 만들면 링크 끝의 `ppid=`를 의원 카드 QR 대상(소개 페이지 `?c=clinic`의 스토어 버튼)에 붙인다
  - 프로모션 텍스트는 심사 없이 바뀌므로 계절에 맞춰 바꾼다 (출시 주 안은 `APP_STORE.md` 1절)
  - 키워드: 출시 2주 뒤 검색 유입을 보고 노출 없는 단어 교체 (1.1 제출 때)

## 3. 소개 페이지 (M2)

- 주소: https://masense-privacy.vercel.app/app (처리방침 `/`와 같은 Vercel 프로젝트, 파일 `docs/privacy/app/index.html`, 이미지 `docs/privacy/app/img/`)
- 내용: 한 줄 메시지, 기록하는 것 4가지, 리포트 한 장, 위젯·Siri·워치, 개인정보(서버 없음), 하지 않는 것, 역할·연령 고지. 공유 미리보기 이미지 `img/og.png`
- App Store 받기 버튼은 항상 보인다. 앱이 2026-12-25 17:00(한국 시간)에 공개되어, 1/5까지 버튼을 숨기던 `LAUNCH` 날짜 조건을 없앴다 (2026-12-30 Han 승인). 예전 링크의 `&launched`는 그대로 열리며 아무 영향이 없다
- 배포: GitHub Pages나 Git 자동 배포가 아니라 Vercel 프로젝트 `masense-privacy`에 손으로 올린다. **main에 머지해도 저절로 바뀌지 않는다.** 저장소 밖 복사본에서 `npx vercel --prod` (`TESTFLIGHT.md`의 처리방침 재배포 절차)
- 들어온 경로: 주소 끝 `?c=clinic`처럼 붙이면 버튼의 캠페인(ct)이 그 이름이 된다. 허용 값은 스크립트의 `CHANNELS`. `PROVIDER_TOKEN`이 비어 있으면 캠페인 없이 일반 스토어 링크다 (0절 pt 받으면 채움)
- 페이지에는 분석 도구·쿠키가 없다. 처리방침을 바꿀 필요가 없다

## 4. 의원 안내 키트 (M1)

| 파일 (프로젝트 파일 `marketing/clinic-kit/`) | 쓰는 곳 |
|---|---|
| `clinic-onepager.pdf` | 의료진께 드리는 A4 한 장: 리포트에 담기는 것, 앱이 하지 않는 것, 개인정보, 권하는 한마디. 무상·이해관계 없음 고지 |
| `patient-card.pdf` | A4에 A6 카드 네 장 (점선 자르기). 환자용: 3단계 안내 + QR(소개 페이지 `?c=clinic`) |
| `sample-report.pdf` | 앱이 예시 데이터로 만든 실제 리포트 A4 (스크린샷 CI가 `-exportSampleReport`로 뽑는다). 실제 환자 정보 아님 |

- 원본: `docs/marketing/clinic-kit/*.html`, PDF 만들기 `node scripts/make_marketing_kit.js <폴더>` (Playwright + 한글 글꼴). 리포트 그림 `report.png`는 `sample-report.pdf` 첫 장
- 전달 순서: ① Han이 다니는 의원 담당 선생님께 진료 때 리포트를 직접 보여 드리며 "써 보니 이렇게 정리된다"고 소개 → ② 괜찮다고 하시면 안내 한 장 + 카드 몇 장을 놓고 감 → ③ 다른 의원은 방문보다 아래 이메일로 먼저
- 하지 않는 것: 대가·할인 코드 대량 제공, "이 의원 추천 앱" 같은 표현, 의원 이름을 앱·페이지에 싣기, 환자 정보 받기

의원 이메일 초안 (제목: 진료 전 리포트를 정리해 오는 환자용 기록 앱을 소개드립니다)

```
안녕하세요. 주 1회 주사 치료를 받는 분을 위한 기록 앱 "마선생"을 만든 개발자입니다.

진료 때 환자가 지난 몇 주의 투약일·주사 부위·투약 후 컨디션·체중을 기억에 기대 설명하는 일이 많다고 느껴, 이 기록을 A4 한 장 리포트로 정리하는 iPhone 앱을 만들었습니다. 예시 데이터로 만든 리포트와 의료진용 안내 한 장을 첨부합니다.

앱은 투약 계획을 제안하거나 증상을 해석하지 않고 기록만 정리합니다. 회원가입·서버·분석 도구가 없어 환자 기록은 환자 기기와 본인 iCloud에만 있습니다.

진료에 도움이 될 것 같으시면 환자분들께 "다음 진료 때 리포트를 보여 달라"고 한마디 해 주시면 됩니다. 안내 카드가 필요하시면 보내 드리겠습니다. 이 소개에는 어떤 대가나 약정도 없습니다.

앱 소개: https://masense-privacy.vercel.app/app?c=clinic
감사합니다.
```

## 5. 주간 정보 글 (M3)

- 원고 10편: `docs/marketing/POSTS.md` (예고 2, 출시 1, 정보 7). 편마다 스레드 글, 인스타 캡션·해시태그, 블로그 본문, 출처, 링크 경로
- 카드 이미지: 편마다 1080x1350 5장, 프로젝트 파일 `marketing/cards/<글>-1.png`~`-5.png`. 인스타 캐러셀에 그대로, 스레드에는 1·2장, 블로그에는 본문 사이에
- 일정: 예고 12/22·12/29(월) 저녁 8시, 출시일 오전 9시, 정보 글 1/13부터 매주 화요일 저녁 8시
- 계정: 개인 계정보다 "마선생" 이름의 스레드·인스타 계정을 새로 만드는 것을 권한다 (프로필 링크 = 소개 페이지 `?c=instagram`). 프로필 소개: `처방은 의사가, 기록은 마선생이. 주 1회 주사 기록과 진료 전 리포트. 회원가입 없음, 서버 없음.`
- 원고 고치기: `scripts/marketing_posts.py`의 `POSTS` → `python3 scripts/marketing_posts.py md > docs/marketing/POSTS.md`, 카드는 `python3 scripts/marketing_posts.py html <폴더> && node scripts/render_cards.js <폴더>`
- 해시태그 "#다이어트주사"는 쓰지 않았다. Han이 허용한 범위는 스토어 키워드다. 쓰고 싶으면 Han이 정한다
- 댓글 대응: 약 이름·가격·구매처·증상 질문에는 "앱은 기록만 돕습니다. 처방·구매·증상은 의료진과 상의하세요" 한 줄

### 5.1 숏폼 클립

릴스·쇼츠용 세로 영상 7편(출시 전 3, 출시 뒤 4)과 캡션·일정은 `docs/marketing/SHORTS.md`, 영상은 프로젝트 파일 `marketing/shorts/`. 출시일에는 `launch.mp4`도 함께 올린다.

## 6. 출시일 준비 (M5)

### 6.1 베타 테스터 안내와 리뷰 부탁

마지막 베타 빌드(1.0 후보)의 TestFlight "테스트할 내용"(`docs/asc/what-to-test.txt`)과, 출시 후 베타 그룹에 보내는 글. 보상 없이 부탁만 한다.

```
마선생 베타에 함께해 주셔서 감사합니다.

[출시 전 마지막 베타]
1월 초 App Store 정식 출시 전 마지막 빌드입니다. 지금까지의 기록은 정식 버전에서도 그대로 이어집니다(같은 앱, 같은 iCloud).

[정식 출시 뒤]
App Store 버전으로 업데이트하면 TestFlight 앱 없이 쓰실 수 있습니다. 써 보셨다면 App Store에 솔직한 리뷰 한 줄을 남겨 주세요. 좋았던 점도, 아쉬웠던 점도 다음 업데이트에 반영합니다. 리뷰에 대한 보상은 없습니다.

[문제가 있으면]
설정 > 정보 > 문제 보내기, 또는 TestFlight 스크린샷 피드백으로 알려 주세요.

마선생은 의학적 조언이나 진단을 하지 않는 기록 도구입니다. 처방과 치료 결정은 담당 의사에게 있습니다.
```

- 결제가 정해지면(베타 때 열려 있던 리포트 내보내기가 1.0에서 유료가 되면) 위 글 "[정식 출시 뒤]"에 한 줄 더한다: `정식 버전에서 리포트 PDF 내보내기는 한 번 구매로 쓰실 수 있습니다. 기록·알림·컨디션 체크는 계속 무료입니다.` (A6)

### 6.2 피처링 추천 (App Store Connect > 피처링 > 추천)

12/15까지 제출. 유형 "App Launch(새 앱 출시)", 게시일 출시 예정일, 지역 대한민국. 설명은 영어로 쓰는 편이 검토가 빠르다.

```
Nomination name: Masense 1.0 launch (Korea)
Type: App Launch
Publish date: 2027-01-05 (manual release, Jan 2-5)
Countries: South Korea

Description:
Masense (마선생) is a calm, judgment-free record keeper for adults on a once-weekly injection therapy prescribed by their doctor. It logs dose dates and injection sites on a body map, symptoms 24 and 48 hours after each dose, weight and body composition from Apple Health, and protein and strength-training habits, then turns everything into a one-page A4 report to show the doctor at the next visit, in Korean or English.

Built for Apple platforms only: interactive Home and Lock Screen widgets that log a dose in one tap, App Intents for Siri and Shortcuts, an Apple Watch app with complications, HealthKit (read-only), and private CloudKit sync across the user's own devices.

Privacy by design: no account, no server, no analytics or ad SDKs. Records stay on the device and in the user's private iCloud database.

The app never recommends doses, interprets symptoms, sets weight goals, or uses streaks and rankings. Its message is "Your doctor prescribes, Masense keeps the record." Made by an independent developer in Korea.

New Year is when many people start or review their care plans, and Masense helps them walk into their first visit of the year with a clear record.

Supplemental materials: https://masense-privacy.vercel.app/app
```

- 개발 계기(본인·가족이 치료를 받는 등)가 있다면 설명 끝에 한 문장 더하면 검토자에게 잘 읽힌다. 사실일 때만

### 6.3 메이커 커뮤니티 (출시일)

디스콰이엇(disquiet.io, 프로덕트 등록 + 메이커로그)과 긱뉴스(news.hada.io, Show GN). 사용자보다 개발자·창업자가 많지만 초기 리뷰·입소문·기사로 이어지는 길이다. 링크는 `?c=disquiet`, `?c=geeknews`.

```
[Show GN] 마선생 – 서버 없는 주 1회 주사 기록 앱 (SwiftUI·SwiftData·CloudKit)

주 1회 주사 치료를 받는 분이 투약일·주사 부위·투약 후 컨디션·체중을 기록하고, 진료 전에 A4 한 장 리포트로 정리하는 iOS·watchOS 앱을 혼자 만들어 오늘 출시했습니다.

만들며 정한 것
- 서버·회원가입·분석 SDK 없음. SwiftData + 개인 CloudKit 비공개 DB로 내 기기끼리만 동기화
- 의료 경계: 투약 계획 제안·증상 해석·목표 체중·스트릭 없음. 이 금지선을 스크립트로 만들어 CI에서 매 푸시마다 검사
- 위젯 인터랙션(잠금 화면 포함), App Intents(Siri), 워치 앱·컴플리케이션, HealthKit 읽기 전용
- 리포트는 SwiftUI ImageRenderer로 A4 PDF, 한국어·영어

(넣을지 Han이 정할 문단) Xcode 없는 환경에서 Claude Code로 작업하고 GitHub Actions의 macOS 러너로 테스트·TestFlight 업로드·스토어 스크린샷까지 돌렸습니다. 궁금한 점 답하겠습니다.

https://masense-privacy.vercel.app/app?c=geeknews
```

- 디스콰이엇 한 줄 소개: `처방은 의사가, 기록은 마선생이. 주 1회 주사 기록과 진료 전 리포트 한 장.` 본문은 위 글에서 기술 이야기를 줄이고 "왜 만들었나"(POSTS.md t2)를 앞에

## 7. 캠페인 링크 (M6)

App Store Connect 캠페인 링크는 `ct`(캠페인 이름)만 바꿔 계속 만들 수 있다. `pt`는 계정마다 하나로, 첫 링크를 만들면 생긴다 (0절). 집계는 같은 캠페인으로 처음 받은 사람이 5명을 넘어야 보이고, 추적 동의한 사용자만 센다 (Apple 통계라 처리방침과 무관).

| 경로 | ct | 어디에 쓰나 |
|---|---|---|
| 소개 페이지 직접 | `landing` | 소개 페이지 기본 |
| 의원 카드·안내 QR | `clinic` | 소개 페이지 `?c=clinic` |
| 스레드 | `threads` | `?c=threads` |
| 인스타그램 프로필 | `instagram` | `?c=instagram` |
| 블로그 | `blog` | `?c=blog` |
| 베타 안내 | `beta` | TestFlight 안내 글 |
| 디스콰이엇 | `disquiet` | 출시일 글 |
| 긱뉴스 | `geeknews` | 출시일 글 |
| 카카오톡 공유 | `kakao` | 지인에게 보낼 때 |

스토어 직접 링크 형식 (소개 페이지를 거치지 않을 때): `https://apps.apple.com/app/apple-store/id6826698144?pt=<pt>&ct=<ct>&mt=8`

## 8. 측정 (서버 없이)

- App Store Connect > 분석: 노출·제품 페이지 조회·첫 다운로드, 획득 > 캠페인(위 표), 검색어 유입
- 매주 정보 글을 올린 다음 날 한 번 보고, 반응이 큰 주제를 다음 글 앞에 둔다
- 별점·리뷰: 출시 첫 2주는 매일 읽고 답한다 (답글도 존댓말·느낌표 없음·판단 없음)
- 앱 안 평가 요청은 1.0에 들어 있다 (`RULES.md` R33, D55). 출시 첫 2주 별점 흐름을 그 규칙과 함께 본다

## 9. 하지 않기로 한 것

- 유료 광고(Apple Search Ads 등): 가격·결제가 정해진 뒤 다시 본다. 건강·의료 광고 심사도 따로 있다
- 비만·다이어트 카페에 홍보 글, 체험단·리뷰 대가, 인플루언서 협찬: 1절 6·7, 의료광고 오해
- 전후 사진·감량 후기 공유 이벤트: 1절 2
