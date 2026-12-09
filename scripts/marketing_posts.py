#!/usr/bin/env python3
"""주간 정보 글(M3) 원고와 카드 이미지용 HTML을 한곳에서 만든다. docs/MARKETING.md 5

사용:
  python3 scripts/marketing_posts.py md    > docs/marketing/POSTS.md   원고 문서
  python3 scripts/marketing_posts.py html  <출력 폴더>                 카드 HTML (node로 PNG를 찍는다)
  python3 scripts/marketing_posts.py check                              금지 표현 점검

원칙 (COMPLIANCE.md, MARKETING.md 1): 약 이름·상표·효과·감량 수치 없음, 증상 해석·대처법 없음,
가격·구매처 없음, 느낌표·이모지 없음, 건강 정보는 출처를 달고 "의사와 상의하세요"로 끝낸다.
"""

import html
import pathlib
import sys

LANDING = "masense-privacy.vercel.app/app"
TAGS_BASE = ["#마선생", "#주사기록", "#진료준비", "#건강기록", "#기록습관"]

# 각 글: id, 게시일(한국 시간), 제목, 카드(첫 장 제목 + 내용 장 3개), 스레드 글, 인스타 캡션 첫 문단, 블로그 본문, 출처, 링크 경로(c=)
POSTS = [
    {
        "id": "t1", "date": "2026-12-22 (월) 오후 8시", "kind": "출시 예고 1",
        "title": "지난주 주사, 어느 쪽에 맞으셨나요",
        "cards": [
            ("기억나시나요", "지난주 주사를 맞은 요일, 맞은 부위, 그다음 날 컨디션. 진료실에서 갑자기 물으면 바로 떠오르지 않습니다."),
            ("진료는 짧습니다", "몇 주에 한 번, 몇 분 남짓한 진료 시간에 지난 몇 주를 기억으로 설명하기는 쉽지 않습니다."),
            ("그래서 만들었습니다", "투약 날짜와 부위, 투약 후 컨디션, 체중을 적어 두었다가 진료 전에 한 장으로 정리해 주는 앱, 마선생. 1월 초에 나옵니다."),
        ],
        "threads": "지난주 주사, 어느 쪽 배에 맞으셨나요. 그다음 날 컨디션은 어땠나요.\n\n진료실에서 갑자기 물으면 생각이 잘 안 납니다. 그래서 주 1회 주사 치료를 받는 분이 투약 날짜와 부위, 투약 후 컨디션, 체중을 적어 두고 진료 전에 한 장으로 정리하는 앱을 만들었습니다.\n\n이름은 마선생입니다. 처방은 의사가, 기록은 마선생이. 1월 초 App Store에 나옵니다.",
        "insta": "진료실에서 \"지난 몇 주 어땠어요?\"라는 질문에 기억 대신 기록으로 답할 수 있도록. 주 1회 주사 기록 앱 마선생이 1월 초에 나옵니다.",
        "blog": [
            "주 1회 주사 치료를 받다 보면 한 주가 금방 지나갑니다. 지난주 주사를 맞은 요일, 맞은 부위, 그다음 날 컨디션이 어땠는지 진료실에서 갑자기 물으면 바로 떠오르지 않습니다.",
            "진료는 몇 주에 한 번, 몇 분 남짓입니다. 그 짧은 시간에 지난 몇 주를 기억으로 설명하는 일은 생각보다 어렵습니다.",
            "마선생은 이 문제 하나를 위해 만든 기록 앱입니다. 투약 날짜와 부위, 투약 후 24·48시간 컨디션, 체중을 적어 두면 진료 전에 A4 한 장 리포트로 정리해 줍니다. 앱은 기록하고 정리할 뿐 판단하지 않습니다. 처방과 치료 결정은 담당 의사에게 있습니다.",
            "2027년 1월 초 App Store에 나옵니다. 소개 페이지에서 먼저 둘러보실 수 있습니다.",
        ],
        "sources": [],
        "c": "threads",
    },
    {
        "id": "t2", "date": "2026-12-29 (월) 오후 8시", "kind": "출시 예고 2 (만든 이야기)",
        "title": "서버 없는 건강 기록 앱을 만든 이유",
        "cards": [
            ("가장 민감한 기록", "투약 기록, 체중, 컨디션. 건강 기록은 남에게 보이고 싶지 않은 정보입니다."),
            ("그래서 서버가 없습니다", "회원가입도, 운영자 서버도, 분석·광고 도구도 없습니다. 기록은 내 기기와 내 iCloud에만 있습니다."),
            ("판단도 하지 않습니다", "점수, 랭킹, 목표 체중이 없습니다. 체중이 늘어도 줄어도 앱은 \"기록했습니다.\"라고만 말합니다."),
        ],
        "threads": "건강 기록 앱을 만들면서 가장 먼저 정한 것은 \"서버를 두지 않는다\"였습니다.\n\n투약 기록, 체중, 컨디션은 가장 민감한 정보입니다. 그래서 마선생에는 회원가입도, 운영자 서버도, 분석·광고 도구도 없습니다. 기록은 내 기기와 내 iCloud 비공개 저장소에만 있고, 만든 사람도 볼 수 없습니다.\n\n그리고 판단하지 않기로 했습니다. 점수도 목표 체중도 없습니다. 체중이 늘어도 줄어도 \"기록했습니다.\"\n\n1월 초에 나옵니다.",
        "insta": "회원가입 없음, 운영자 서버 없음, 분석·광고 도구 없음. 건강 기록은 내 기기와 내 iCloud에만 두는 기록 앱 마선생을 만든 이야기입니다.",
        "blog": [
            "마선생을 만들면서 기능보다 먼저 정한 원칙이 두 가지 있습니다.",
            "첫째, 서버를 두지 않습니다. 투약 기록, 체중, 컨디션은 남에게 보이고 싶지 않은 정보입니다. 마선생에는 회원가입이 없고, 운영자 서버가 없고, 분석·광고 도구가 없습니다. 기록은 사용자의 기기와 본인 iCloud 비공개 저장소에만 저장됩니다. iPhone을 여러 대 쓰거나 Apple Watch를 쓰면 본인 iCloud로 같은 기록을 봅니다. 만든 사람도 그 기록을 볼 수 없습니다.",
            "둘째, 판단하지 않습니다. 앱에는 점수, 랭킹, 칼로리 목표, 목표 체중이 없습니다. 투약 계획을 제안하지 않고, 증상을 해석하지 않습니다. 체중이 늘어도 줄어도 앱은 \"기록했습니다.\"라고만 말합니다. 판단은 진료실에서, 의사와 함께 하는 일이기 때문입니다.",
            "그 대신 진료 전에 기록을 한 장으로 정리하는 데 힘을 쏟았습니다. 1월 초에 App Store에서 만나실 수 있습니다.",
        ],
        "sources": [],
        "c": "threads",
    },
    {
        "id": "launch", "date": "출시일 (1월 2~5일) 오전 9시", "kind": "출시",
        "title": "처방은 의사가, 기록은 마선생이",
        "cards": [
            ("투약", "투약일 알림, 다음 투약까지 카운트다운, 바디맵에 최근 사용 부위와 날짜."),
            ("컨디션과 생활", "투약 후 24·48시간 컨디션, 체중·단백질·근력운동. Apple 건강 앱에서 읽거나 직접 입력합니다."),
            ("진료 전 리포트", "기록을 A4 한 장으로. 화면으로 보여 주거나 PDF로 보내고, 영어로도 만들 수 있습니다."),
        ],
        "threads": "마선생이 오늘 App Store에 나왔습니다.\n\n주 1회 주사 치료를 받는 분을 위한 기록 앱입니다.\n- 투약 날짜와 부위, 다음 투약까지 카운트다운\n- 투약 후 24·48시간 컨디션 기록\n- 체중·단백질·근력운동 (Apple 건강 앱 연동)\n- 진료 전 리포트 A4 한 장\n- 위젯, Siri, Apple Watch에서 바로 기록\n\n회원가입 없고, 기록은 내 기기와 내 iCloud에만 둡니다. 처방은 의사가, 기록은 마선생이.\n\nApp Store에서 \"마선생\"을 검색해 주세요.",
        "insta": "마선생이 App Store에 나왔습니다. 주 1회 주사 치료를 받는 분이 투약·컨디션·체중을 기록하고 진료 전에 한 장으로 정리하는 앱입니다. App Store에서 \"마선생\"을 검색하거나 프로필 링크를 눌러 주세요.",
        "blog": [
            "주 1회 주사 치료를 받는 분을 위한 기록 앱 마선생이 App Store에 나왔습니다.",
            "투약: 투약일 알림과 다음 투약까지 카운트다운, 바디맵에 최근 사용 부위와 날짜가 보입니다. 늦거나 일찍 맞은 날, 빠진 기록도 나중에 채울 수 있습니다.",
            "컨디션과 생활: 투약 후 24·48시간 컨디션을 증상과 강도로 기록합니다. 체중·체지방률·제지방량·운동·잠·걸음 수·물 섭취는 Apple 건강 앱에서 읽고, 단백질과 근력운동도 함께 적습니다.",
            "진료: 기간을 고르면 투약 타임라인, 체중 흐름, 컨디션, 습관, 물어볼 것을 A4 한 장 리포트로 만듭니다. 영어 리포트도 됩니다.",
            "어디서나: 홈 화면·잠금 화면 위젯, Siri와 단축어, Apple Watch에서 바로 기록합니다.",
            "마선생은 의학적 조언이나 진단, 치료를 하지 않는 기록 도구입니다. 처방과 치료 결정은 담당 의사에게 있습니다. 의사의 처방을 받은 만 19세 이상 성인을 위한 앱입니다.",
        ],
        "sources": [],
        "c": "instagram",
    },
    {
        "id": "w1", "date": "1월 13일 (화) 오후 8시", "kind": "정보 1",
        "title": "진료 전에 챙겨 갈 것 다섯 가지",
        "cards": [
            ("1. 투약한 날과 빠진 주", "예정대로 맞은 주, 늦거나 일찍 맞은 주, 빠진 주. 날짜만 있어도 대화가 쉬워집니다."),
            ("2·3. 컨디션과 체중", "투약 후 며칠 동안 어떤 증상이 얼마나 있었는지, 체중은 어떻게 흘렀는지 기록 그대로."),
            ("4·5. 생활과 물어볼 것", "단백질·근력운동 기록, 그리고 진료 때 물어볼 것을 미리 적어 두면 빠뜨리지 않습니다."),
        ],
        "threads": "진료 전에 챙겨 가면 대화가 쉬워지는 것 다섯 가지.\n\n1. 투약한 날짜와 빠진 주\n2. 투약 후 컨디션 (증상과 정도)\n3. 체중 흐름\n4. 단백질·근력운동 같은 생활 기록\n5. 물어볼 것 메모\n\n판단은 의사와 함께 하는 일이고, 기록은 그 대화를 돕는 자료입니다. 마선생은 이 다섯 가지를 A4 한 장으로 정리해 드립니다.",
        "insta": "진료 시간은 짧고, 지난 몇 주는 길었습니다. 진료 전에 챙겨 가면 대화가 쉬워지는 다섯 가지를 정리했습니다.",
        "blog": [
            "주 1회 주사 치료는 몇 주에 한 번 진료를 받으며 이어집니다. 짧은 진료 시간에 지난 몇 주를 설명하려면 미리 정리해 두는 편이 수월합니다.",
            "1. 투약한 날짜와 빠진 주: 예정대로 맞은 주, 늦거나 일찍 맞은 주, 빠진 주를 날짜로 적어 둡니다.",
            "2. 투약 후 컨디션: 어떤 증상이 투약 후 언제, 어느 정도였는지 기록 그대로 가져갑니다. 원인을 짐작해 적기보다 있었던 일을 적는 편이 대화에 도움이 됩니다.",
            "3. 체중 흐름: 한두 번의 숫자보다 몇 주의 흐름을 함께 보여 줍니다.",
            "4. 생활 기록: 단백질을 챙긴 날, 근력운동을 한 날처럼 생활 기록도 함께 가져갑니다.",
            "5. 물어볼 것: 진료실에 들어가면 잊기 쉽습니다. 생각날 때 적어 두세요.",
            "마선생은 이 다섯 가지를 기록해 두었다가 진료 전에 A4 한 장 리포트로 정리합니다. 리포트는 대화를 돕는 자료일 뿐이고, 처방과 치료 결정은 담당 의사에게 있습니다. 개인 상황은 의사와 상의하세요.",
        ],
        "sources": [],
        "c": "blog",
    },
    {
        "id": "w2", "date": "1월 20일 (화) 오후 8시", "kind": "정보 2",
        "title": "주사 부위, 어떻게 기록할까",
        "cards": [
            ("돌아가며 쓰는 부위", "피하 주사는 같은 자리에 반복해서 맞지 않도록 부위를 돌아가며 쓰라는 안내가 흔합니다."),
            ("날짜와 부위를 함께", "언제 어느 부위에 맞았는지 적어 두면 다음 부위를 고르기 쉽고, 진료 때도 바로 보여 줄 수 있습니다."),
            ("어디에 맞을지는 의료진 안내대로", "쓸 수 있는 부위와 방법은 처방한 의료진과 약 설명서의 안내를 따르세요."),
        ],
        "threads": "주사 부위, 어떻게 기록하고 계신가요.\n\n피하 주사는 같은 자리에 반복해서 맞지 않도록 부위를 돌아가며 쓰고, 날짜와 부위를 적어 두라는 안내가 흔합니다.\n\n마선생은 바디맵에서 부위를 누르면 날짜와 함께 기록되고, 최근에 쓴 부위와 날짜가 보입니다.\n\n어느 부위에 어떻게 맞을지는 처방한 의료진과 약 설명서의 안내를 따르세요.",
        "insta": "언제, 어느 부위에 맞았는지. 바디맵에서 한 번 누르면 날짜와 함께 기록됩니다. 쓸 수 있는 부위와 방법은 처방한 의료진의 안내를 따르세요.",
        "blog": [
            "피하 주사에 관한 환자 안내 자료에는 같은 자리에 반복해서 맞지 않도록 부위를 돌아가며 쓰고, 날짜와 부위를 기록해 두라는 내용이 흔히 들어 있습니다.",
            "주 1회라면 한 주 전에 어디에 맞았는지 기억하기가 오히려 어렵습니다. 날짜와 부위를 함께 적어 두면 다음 부위를 고르기 쉽고, 진료 때 부위 이야기가 나와도 바로 보여 줄 수 있습니다.",
            "마선생에서는 투약 기록 화면의 바디맵에서 부위를 누르면 날짜와 함께 저장됩니다. 최근에 쓴 부위에는 날짜가 표시됩니다.",
            "쓸 수 있는 부위와 주사 방법은 약마다 다를 수 있습니다. 처방한 의료진과 약 설명서의 안내를 따르시고, 궁금한 점은 의사나 약사와 상의하세요.",
        ],
        "sources": [
            "Michigan Medicine, Giving a Subcutaneous Injection (환자 안내문): https://www.med.umich.edu/1libr/NursingUnits/Giving_Subcutaneous_Injection.pdf",
        ],
        "card_src": "Michigan Medicine 피하 주사 환자 안내문",
        "c": "instagram",
    },
    {
        "id": "w3", "date": "1월 27일 (화) 오후 8시", "kind": "정보 3",
        "title": "단백질 1.2~1.6 g/kg은 어디서 나온 숫자일까",
        "cards": [
            ("체중 1 kg당 1.2~1.6 g", "2025년 미국 생활습관의학회·영양학회 등 네 학회가 함께 낸 권고문에서 감량 중 단백질 목표로 제안한 범위입니다."),
            ("일반적인 범위일 뿐", "신장 질환 등 개인 상황에 따라 달라질 수 있습니다. 내 목표는 의사와 상의해 정하세요."),
            ("마선생에서는", "의사와 정한 목표를 직접 넣고, 끼니마다 대략 기록합니다. 사진으로 반찬 종류를 짐작해 기록을 돕습니다."),
        ],
        "threads": "\"체중 1 kg당 단백질 1.2~1.6 g\"이라는 숫자, 어디서 나왔을까요.\n\n2025년 미국 생활습관의학회(ACLM), 영양학회(ASN), 비만의학회(OMA), 비만학회(TOS)가 함께 낸 권고문에서 감량 중 단백질 목표로 제안한 범위입니다.\n\n일반적인 범위일 뿐이고, 신장 질환 등 개인 상황에 따라 다릅니다. 내 목표는 의사와 상의해 정하세요.\n\n마선생은 정한 목표를 넣고 끼니마다 대략 기록하도록 돕습니다.",
        "insta": "단백질 1.2~1.6 g/kg은 2025년 네 학회 공동 권고문에서 감량 중 목표로 제안한 범위입니다. 일반적인 범위일 뿐, 내 목표는 의사와 상의해 정하세요.",
        "blog": [
            "체중을 줄이는 동안 단백질을 챙기라는 이야기를 자주 듣습니다. 그때 함께 나오는 숫자가 \"체중 1 kg당 하루 1.2~1.6 g\"입니다.",
            "이 범위는 2025년 미국 생활습관의학회(ACLM), 미국영양학회(ASN), 비만의학회(OMA), 비만학회(TOS)가 함께 낸 영양 권고문에서 감량 중 단백질 섭취 목표로 제안한 것입니다.",
            "다만 일반적인 권고 범위일 뿐 모든 사람에게 같은 숫자가 맞지는 않습니다. 신장 질환이 있거나 다른 치료를 받고 있다면 달라질 수 있으니, 내 목표는 의사와 상의해 정하세요.",
            "마선생에서는 의사와 정한 목표를 직접 넣고 끼니마다 단백질을 대략 기록합니다. 식품 칩을 고르거나 사진으로 반찬 종류를 짐작해 기록을 돕고, 양은 사용자가 정합니다. 앱 안의 g은 기록용 추정치이고 영양성분표가 우선입니다.",
        ],
        "sources": [
            "Mozaffarian D, et al. Nutritional priorities to support GLP-1 therapy for obesity: a joint advisory from ACLM, ASN, OMA, and TOS. The American Journal of Clinical Nutrition, 2025. doi:10.1016/j.ajcnut.2025.04.023",
        ],
        "card_src": "ACLM·ASN·OMA·TOS 공동 영양 권고문, American Journal of Clinical Nutrition, 2025",
        "c": "blog",
    },
    {
        "id": "w4", "date": "2월 3일 (화) 오후 8시", "kind": "정보 4",
        "title": "근력운동, 일주일에 며칠",
        "cards": [
            ("주 2일 이상", "세계보건기구(WHO)는 성인에게 주요 근육을 쓰는 근력 활동을 일주일에 2일 이상 하도록 권합니다."),
            ("거창하지 않아도", "의자에서 앉았다 일어서기, 벽 짚고 팔굽혀펴기처럼 집에서 하는 운동도 근력 활동입니다."),
            ("강도는 내 몸에 맞게", "개인 맞춤 운동 처방이 아닙니다. 몸 상태에 맞게 조절하고, 궁금한 점은 의사와 상의하세요."),
        ],
        "threads": "근력운동, 일주일에 며칠이면 될까요.\n\n세계보건기구(WHO) 신체활동 지침(2020)은 성인에게 주요 근육을 쓰는 근력 활동을 주 2일 이상 하도록 권합니다.\n\n집에서 하는 앉았다 일어서기, 벽 짚고 팔굽혀펴기도 근력 활동입니다. 강도는 몸 상태에 맞게, 궁금한 점은 의사와 상의하세요.\n\n마선생은 한 날만 담담하게 기록합니다. 연속 기록이나 점수는 없습니다.",
        "insta": "WHO 신체활동 지침은 성인에게 근력 활동을 주 2일 이상 권합니다. 일반 건강관리 정보이며 개인 맞춤 안내가 아닙니다. 몸 상태에 맞게, 궁금한 점은 의사와 상의하세요.",
        "blog": [
            "세계보건기구(WHO)의 신체활동·좌식행동 지침(2020)은 성인에게 주요 근육을 모두 쓰는 중간 강도 이상의 근력 활동을 일주일에 2일 이상 하도록 권합니다.",
            "근력 활동이라고 해서 꼭 헬스장에 가야 하는 것은 아닙니다. 의자에서 앉았다 일어서기, 벽을 짚고 하는 팔굽혀펴기, 계단 오르기처럼 집에서 하는 운동도 여기에 들어갑니다.",
            "이 글은 일반 건강관리 정보이며 개인 맞춤 운동 처방이 아닙니다. 몸 상태에 맞게 강도를 조절하시고, 궁금한 점은 의사와 상의하세요.",
            "마선생은 근력운동을 한 날을 기록하고, 진료 전 리포트에 횟수로 담습니다. 연속 기록, 배지, 점수는 두지 않았습니다.",
        ],
        "sources": [
            "WHO guidelines on physical activity and sedentary behaviour (2020): https://www.who.int/publications/i/item/9789240015128",
        ],
        "card_src": "WHO 신체활동·좌식행동 지침, 2020",
        "c": "instagram",
    },
    {
        "id": "w5", "date": "2월 10일 (화) 오후 8시", "kind": "정보 5",
        "title": "투약 후 컨디션, 기록만 해 두는 이유",
        "cards": [
            ("있었던 일을 그대로", "어떤 증상이, 투약 후 언제, 어느 정도였는지. 원인을 짐작하기보다 있었던 일을 적습니다."),
            ("흐름은 의사와 함께", "몇 주를 나란히 놓고 보는 일은 진료실에서 의사와 함께 합니다. 앱은 해석하지 않습니다."),
            ("심하면 바로 상담", "증상이 심하면 다음 진료를 기다리지 말고 의사와 상담하세요."),
        ],
        "threads": "마선생은 투약 후 24시간, 48시간에 컨디션을 묻습니다. 그리고 기록만 합니다.\n\n증상이 왜 생겼는지, 어떻게 해야 하는지 앱이 말하지 않는 이유는 그 판단이 의사의 몫이기 때문입니다. 앱이 할 일은 있었던 일을 빠짐없이 적어 진료실에 가져가게 돕는 것입니다.\n\n증상이 심하면 다음 진료를 기다리지 말고 의사와 상담하세요.",
        "insta": "투약 후 24·48시간, 컨디션을 기록만 합니다. 해석은 진료실에서 의사와 함께. 증상이 심하면 바로 의사와 상담하세요.",
        "blog": [
            "마선생은 투약 후 24시간과 48시간에 컨디션을 묻습니다. 증상을 고르고 정도를 고르면 기록이 끝납니다.",
            "앱은 증상이 왜 생겼는지, 어떻게 해야 하는지 말하지 않습니다. 그 판단은 의사의 몫이기 때문입니다. 대신 몇 주 동안의 기록을 진료 전 리포트에 증상별 횟수와 정도로 정리해, 진료실에서 의사와 함께 볼 수 있게 합니다.",
            "기록은 원인을 짐작해 적기보다 있었던 일을 그대로 적을 때 쓸모가 큽니다. 언제 시작했는지, 어느 정도였는지, 얼마나 이어졌는지만으로도 대화가 달라집니다.",
            "증상이 심하면 다음 진료를 기다리지 말고 의사와 상담하세요.",
        ],
        "sources": [],
        "c": "threads",
    },
    {
        "id": "w6", "date": "2월 17일 (화) 오후 8시", "kind": "정보 6",
        "title": "기록이 빠진 주가 있어도 괜찮습니다",
        "cards": [
            ("빈칸은 빈칸대로", "기록이 없는 주는 리포트에 빈칸으로 남습니다. 숨기지도, 꾸짖지도 않습니다."),
            ("나중에 채워도 됩니다", "생각났을 때 지난 날짜로 투약을 기록하면 그 주의 빈칸이 채워집니다."),
            ("연속 기록이 없는 이유", "기록은 경쟁이 아니라 진료를 위한 자료라서, 연속 일수나 보상을 두지 않았습니다."),
        ],
        "threads": "한 주 기록을 놓쳤다고 처음부터 다시 시작할 필요는 없습니다.\n\n마선생에는 연속 기록, 배지, 점수가 없습니다. 기록이 없는 주는 리포트에 빈칸으로 남고, 생각났을 때 지난 날짜로 채우면 됩니다.\n\n기록은 경쟁이 아니라 진료실에 가져갈 자료이기 때문입니다.",
        "insta": "기록이 빠진 주는 빈칸으로 남고, 생각났을 때 채우면 됩니다. 마선생에는 연속 기록도 보상도 없습니다.",
        "blog": [
            "기록 앱을 쓰다 한 주를 놓치면 다시 시작하기가 망설여집니다. 연속 기록이 끊기는 것이 아쉬워서이기도 합니다.",
            "마선생에는 연속 일수, 배지, 점수가 없습니다. 기록이 없는 주는 리포트에 빈칸으로 남고, 생각났을 때 지난 날짜로 투약을 기록하면 그 주의 빈칸이 채워집니다.",
            "기록은 잘하고 못하고를 가리는 일이 아니라 진료실에 가져갈 자료를 모으는 일입니다. 빈칸이 있는 기록도 빈칸이 없는 기억보다 도움이 됩니다.",
        ],
        "sources": [],
        "c": "threads",
    },
    {
        "id": "w7", "date": "2월 24일 (화) 오후 8시", "kind": "정보 7 (기능)",
        "title": "투약 기록, 앱을 열지 않고 10초",
        "cards": [
            ("위젯", "투약일에는 홈 화면·잠금 화면 위젯 버튼으로 바로 기록합니다. 10분 안에는 되돌릴 수 있습니다."),
            ("Siri", "\"마선생 투약 기록\", \"마선생 다음 투약 언제\". 부위는 나중에 앱에서 넣으면 됩니다."),
            ("Apple Watch", "손목에서 다음 투약 확인, 투약·컨디션 기록. 시계 화면에 남은 날을 둘 수 있습니다."),
        ],
        "threads": "투약 기록을 자꾸 잊는다면, 앱을 열지 않고 기록하는 방법 세 가지.\n\n1. 위젯: 투약일에 홈 화면·잠금 화면 위젯 버튼 한 번\n2. Siri: \"마선생 투약 기록\"\n3. Apple Watch: 손목에서 기록, 시계 화면에 다음 투약까지 남은 날\n\n부위는 나중에 앱에서 넣으면 됩니다.",
        "insta": "위젯, Siri, Apple Watch. 투약일에 앱을 열지 않고 기록하는 세 가지 방법입니다.",
        "blog": [
            "주 1회라서 오히려 잊기 쉽습니다. 마선생은 앱을 열지 않고 기록하는 길을 세 가지 두었습니다.",
            "위젯: 투약일에는 홈 화면과 잠금 화면 위젯에 기록 버튼이 나타납니다. 누르면 바로 기록되고, 10분 안에는 되돌릴 수 있습니다.",
            "Siri와 단축어: \"마선생 투약 기록\"이라고 말하면 기록되고, \"마선생 다음 투약 언제\"라고 물으면 다음 투약일을 알려 줍니다.",
            "Apple Watch: 손목에서 다음 투약을 확인하고 투약과 컨디션을 기록합니다. 시계 화면 컴플리케이션으로 다음 투약까지 남은 날을 둘 수 있습니다.",
            "이렇게 넣은 기록은 부위가 비어 있으니, 나중에 앱의 오늘 화면에서 부위를 넣으면 됩니다.",
        ],
        "sources": [],
        "c": "instagram",
    },
]

CLOSING = ("마선생", "처방은 의사가, 기록은 마선생이.\nApp Store에서 \"마선생\"")

FORBIDDEN = ["!", "！", "용량", "증량", "다음 단계", "목표 체중", "목표까지", "칼로리 목표", "랭킹",
             "좋음", "나쁨", "잘함", "잘했", "부족", "충분", "성공", "실패", "달성", "축하",
             "살 빠", "살빠", "요요", "감량 효과", "kg 빠", "가격", "구매처", "직구", "해외 구매", "최저가"]
NEGATABLE = {"목표 체중", "칼로리 목표", "랭킹"}
# 약 이름은 scripts/compliance_check.py의 DRUG_NAMES로 함께 본다 (docs/ 아래 .md를 CI가 점검)


def tags(post):
    extra = {"w2": ["#주사부위"], "w3": ["#단백질"], "w4": ["#근력운동"], "w7": ["#애플워치", "#위젯"],
             "launch": ["#비만치료", "#앱출시"], "t2": ["#개인정보", "#1인개발"]}
    return " ".join(TAGS_BASE + extra.get(post["id"], []))


def link(post):
    return f"https://{LANDING}?c={post['c']}"


def md():
    out = ["# 주간 정보 글 원고 (M3)", "",
           "> `scripts/marketing_posts.py md`로 만든 문서. 원고를 고칠 때는 스크립트의 `POSTS`를 고치고 다시 만든다. 카드 이미지(1080x1350, 장마다 5장)는 같은 스크립트의 `html` + `scripts/render_cards.js`로 만들어 프로젝트 파일 `marketing/cards/`에 둔다. 게시 원칙은 `MARKETING.md` 1",
           "", "| 글 | 게시 (한국 시간) | 제목 | 링크 경로 |", "|---|---|---|---|"]
    for p in POSTS:
        out.append(f"| {p['id']} {p['kind']} | {p['date']} | {p['title']} | `?c={p['c']}` |")
    for p in POSTS:
        out += ["", "---", "", f"## {p['id']} · {p['title']}", "", f"- 게시: {p['date']} · 종류: {p['kind']}",
                f"- 카드: `marketing/cards/{p['id']}-1.png` ~ `{p['id']}-5.png`", f"- 링크: {link(p)}", "",
                "### 스레드 (500자 이내)", "", "```", p["threads"] + f"\n\n{link(p)}", "```", "",
                "### 인스타그램 캡션 (카드 5장과 함께)", "", "```",
                p["insta"] + "\n\n프로필 링크에서 소개 페이지를 볼 수 있습니다.\n\n" + tags(p), "```", "",
                "### 블로그 (네이버 블로그·브런치)", "", f"제목: {p['title']}", "", "```"]
        out += ["\n\n".join(p["blog"])]
        out += ["", f"소개 페이지: {link(p).replace('?c=' + p['c'], '?c=blog')}"]
        if p["sources"]:
            out += ["", "출처"] + [f"- {s}" for s in p["sources"]]
        out += ["", "마선생은 의학적 조언이나 진단을 하지 않는 기록 도구입니다. 건강에 관한 결정은 의사와 상의하세요.", "```"]
    return "\n".join(out) + "\n"


CARD_CSS = """
body{margin:0;background:#000}
.c{width:1080px;height:1350px;position:relative;overflow:hidden;color:#F2F5FA;font-family:"Noto Sans KR",-apple-system,"Apple SD Gothic Neo",sans-serif;word-break:keep-all;
background:radial-gradient(900px 700px at 0% 0%,rgba(127,179,255,.14),transparent 70%),#0B1220;padding:110px 96px;box-sizing:border-box;display:flex;flex-direction:column}
.grid{position:absolute;inset:0;background-image:linear-gradient(rgba(255,255,255,.035) 1px,transparent 1px),linear-gradient(90deg,rgba(255,255,255,.035) 1px,transparent 1px);background-size:54px 54px;pointer-events:none}
.brand{display:flex;align-items:center;gap:20px;font-size:32px;color:#9AA7BD;position:relative}
.brand img{width:64px;height:64px;border-radius:16px}.brand b{color:#F2F5FA}
.no{font-size:30px;color:#7FB3FF;font-weight:600;letter-spacing:.04em;position:relative;margin-top:auto}
h1{font-size:92px;line-height:1.28;font-weight:700;margin:28px 0 0;position:relative;letter-spacing:-.01em}
h2{font-size:70px;line-height:1.3;font-weight:700;margin:24px 0 40px;position:relative}
p{font-size:44px;line-height:1.65;color:#C9D3E3;margin:0;position:relative}
.foot{margin-top:auto;font-size:28px;color:#5E6B82;position:relative;display:flex;justify-content:space-between;border-top:1px solid rgba(255,255,255,.12);padding-top:28px}
.coach{position:absolute;right:80px;bottom:150px;width:260px;opacity:.95}
.src{font-size:26px;color:#5E6B82;margin-top:40px;position:relative;line-height:1.5}
.end h1{margin-top:auto}.end p{margin-top:32px}
.note{font-size:28px;color:#E8D9A8;position:relative;margin-top:48px;line-height:1.6}
"""


def card_html(img_dir):
    icon = f"file://{img_dir}/icon.png"
    coach = f"file://{img_dir}/coach.png"
    parts = [f"<!doctype html><html lang='ko'><head><meta charset='utf-8'><style>{CARD_CSS}</style></head><body>"]
    e = html.escape
    for p in POSTS:
        n = len(p["cards"]) + 2
        foot = lambda i: f"<div class='foot'><span>{e(LANDING)}</span><span>{i} / {n}</span></div>"
        parts.append(f"<div class='c' id='{p['id']}-1'><div class='grid'></div><div class='brand'><img src='{icon}'><span><b>마선생</b> 기록 노트</span></div>"
                     f"<div class='no'>{e(p['kind'])}</div><h1>{e(p['title'])}</h1><img class='coach' src='{coach}'>{foot(1)}</div>")
        for i, (h, body) in enumerate(p["cards"], start=2):
            parts.append(f"<div class='c' id='{p['id']}-{i}'><div class='grid'></div><div class='brand'><img src='{icon}'><span><b>마선생</b></span></div>"
                         f"<div style='margin-top:auto'></div><h2>{e(h)}</h2><p>{e(body)}</p><div style='margin-bottom:auto'></div>{foot(i)}</div>")
        src = f"<div class='src'>출처: {e(p['card_src'])}</div>" if p.get("card_src") else ""
        note = "<div class='note'>마선생은 의학적 조언이나 진단을 하지 않는 기록 도구입니다. 건강에 관한 결정은 의사와 상의하세요.</div>"
        parts.append(f"<div class='c end' id='{p['id']}-{n}'><div class='grid'></div><div class='brand'><img src='{icon}'><span><b>마선생</b></span></div>"
                     f"<h1>처방은 의사가,<br>기록은 마선생이.</h1><p>App Store에서 \"마선생\"<br>주 1회 주사 기록과 진료 전 리포트</p>{src}{note}{foot(n)}</div>")
    parts.append("</body></html>")
    return "\n".join(parts)


def check():
    problems = []
    for p in POSTS:
        texts = [p["title"], p["threads"], p["insta"], *p["blog"]] + [x for c in p["cards"] for x in c]
        for t in texts:
            for w in FORBIDDEN:
                # "목표 체중이 없습니다"처럼 없다고 밝히는 문장은 허용 (스토어 설명과 같음)
                if w in t and not (w in NEGATABLE and ("없" in t or "두지 않" in t)):
                    problems.append(f"{p['id']}: '{w}' — {t[:40]}")
        if len(p["threads"]) + len(link(p)) + 2 > 500:
            problems.append(f"{p['id']}: 스레드 500자 넘음 ({len(p['threads'])})")
    print("\n".join(problems) or f"글 {len(POSTS)}편 점검 통과")
    return 1 if problems else 0


if __name__ == "__main__":
    cmd = sys.argv[1] if len(sys.argv) > 1 else "md"
    if cmd == "md":
        sys.stdout.write(md())
    elif cmd == "html":
        out = pathlib.Path(sys.argv[2])
        out.mkdir(parents=True, exist_ok=True)
        img_dir = pathlib.Path(__file__).resolve().parent.parent / "docs" / "privacy" / "app" / "img"
        (out / "cards.html").write_text(card_html(img_dir), encoding="utf-8")
        print(" ".join(f"{p['id']}-{i}" for p in POSTS for i in range(1, len(p["cards"]) + 3)))
    elif cmd == "check":
        sys.exit(check())
