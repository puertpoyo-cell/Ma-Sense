"""App Store Connect API로 TestFlight 빌드의 글을 넣는다 (.github/workflows/asc-beta.yml에서만 돈다).

- "테스트할 내용"(베타 빌드 현지화 whatsNew) ← docs/asc/what-to-test.txt
- 베타 앱 심사 메모 ← docs/asc/beta-review-notes.txt
- 외부 그룹에 빌드 추가, (고르면) 베타 심사 제출

저장소가 공개라 로그에는 상태만 찍는다. 테스터 정보·키는 찍지 않는다.
"""
import json
import os
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

import jwt  # PyJWT

API = "https://api.appstoreconnect.apple.com"
APP_ID = os.environ["APP_ID"]
VERSION = os.environ["VERSION"]
BUILD = os.environ["BUILD"]
GROUP = os.environ.get("GROUP", "Open beta")
SUBMIT = os.environ.get("SUBMIT", "false") == "true"


def private_key():
    # 붙여 넣을 때 줄 바꿈이 깨진 키도 받는다: 머리글·공백을 걷어 내고 본문만 64자씩 다시 줄 바꿈 (testflight.yml과 같음)
    body = re.sub(r"-----[A-Z ]+-----|\s", "", os.environ["PRIVATE_KEY"])
    lines = "\n".join(body[i:i + 64] for i in range(0, len(body), 64))
    return f"-----BEGIN PRIVATE KEY-----\n{lines}\n-----END PRIVATE KEY-----\n"


def token():
    now = int(time.time())
    return jwt.encode(
        {"iss": os.environ["ISSUER_ID"], "iat": now, "exp": now + 600, "aud": "appstoreconnect-v1"},
        private_key(),
        algorithm="ES256",
        headers={"kid": os.environ["KEY_ID"]},
    )


TOKEN = token()


def call(method, path, body=None, ok=(200, 201, 204)):
    data = json.dumps(body).encode() if body is not None else None
    request = urllib.request.Request(API + path, data=data, method=method)
    request.add_header("Authorization", "Bearer " + TOKEN)
    if data:
        request.add_header("Content-Type", "application/json")
    try:
        with urllib.request.urlopen(request, timeout=60) as response:
            raw = response.read()
            return response.status, (json.loads(raw) if raw else {})
    except urllib.error.HTTPError as error:
        raw = error.read()
        try:
            errors = [(e.get("code"), e.get("detail")) for e in json.loads(raw).get("errors", [])]
        except Exception:
            errors = [("?", "응답을 읽지 못함")]
        print(f"  {method} {path.split('?')[0]} → {error.code} {errors}")
        return error.code, {}


def main():
    what_to_test = open("docs/asc/what-to-test.txt", encoding="utf-8").read().strip()
    notes = open("docs/asc/beta-review-notes.txt", encoding="utf-8").read().strip()
    assert len(what_to_test) <= 4000 and len(notes) <= 4000

    query = urllib.parse.urlencode({
        "filter[app]": APP_ID, "filter[version]": BUILD, "filter[preReleaseVersion.version]": VERSION,
        "fields[builds]": "version,processingState,expired", "limit": 5,
    })
    status, found = call("GET", "/v1/builds?" + query)
    builds = found.get("data", [])
    if not builds:
        print(f"빌드 {VERSION} ({BUILD})를 찾지 못했습니다 (상태 {status})")
        return 1
    build = builds[0]
    build_id = build["id"]
    print(f"빌드 {VERSION} ({BUILD}): {build['attributes'].get('processingState')}")
    failed = False

    # 1. 테스트할 내용
    status, locs = call("GET", f"/v1/builds/{build_id}/betaBuildLocalizations?limit=50")
    existing = locs.get("data", [])
    if existing:
        for loc in existing:
            status, _ = call("PATCH", f"/v1/betaBuildLocalizations/{loc['id']}", {
                "data": {"type": "betaBuildLocalizations", "id": loc["id"], "attributes": {"whatsNew": what_to_test}}})
            print(f"테스트할 내용 [{loc['attributes'].get('locale')}]: {status}")
            failed |= status >= 300
    else:
        status, _ = call("POST", "/v1/betaBuildLocalizations", {
            "data": {"type": "betaBuildLocalizations", "attributes": {"locale": "ko", "whatsNew": what_to_test},
                     "relationships": {"build": {"data": {"type": "builds", "id": build_id}}}}})
        print(f"테스트할 내용 [ko 새로]: {status}")
        failed |= status >= 300

    # 2. 베타 앱 심사 메모
    status, detail = call("GET", f"/v1/apps/{APP_ID}/betaAppReviewDetail?fields[betaAppReviewDetails]=notes")
    detail_id = (detail.get("data") or {}).get("id")
    if detail_id:
        status, _ = call("PATCH", f"/v1/betaAppReviewDetails/{detail_id}", {
            "data": {"type": "betaAppReviewDetails", "id": detail_id, "attributes": {"notes": notes}}})
        print(f"심사 메모: {status}")
        failed |= status >= 300
    else:
        print(f"심사 정보를 찾지 못했습니다 (상태 {status})")
        failed = True

    # 3. 외부 그룹에 빌드 추가
    query = urllib.parse.urlencode({"filter[app]": APP_ID, "filter[name]": GROUP, "fields[betaGroups]": "name,isInternalGroup", "limit": 5})
    status, groups = call("GET", "/v1/betaGroups?" + query)
    group = next((g for g in groups.get("data", []) if g["attributes"].get("name") == GROUP), None)
    if group:
        status, _ = call("POST", f"/v1/betaGroups/{group['id']}/relationships/builds", {"data": [{"type": "builds", "id": build_id}]})
        print(f"그룹 '{GROUP}'에 빌드 추가: {status}")
        failed |= status >= 300
    else:
        print(f"그룹 '{GROUP}'을 찾지 못했습니다 (상태 {status})")
        failed = True

    # 4. 베타 심사 제출 (고른 경우에만)
    if SUBMIT and not failed:
        status, _ = call("POST", "/v1/betaAppReviewSubmissions", {
            "data": {"type": "betaAppReviewSubmissions", "relationships": {"build": {"data": {"type": "builds", "id": build_id}}}}})
        print(f"베타 심사 제출: {status}")
        failed |= status >= 300
    elif not SUBMIT:
        print("베타 심사 제출은 하지 않았습니다 (submit=false)")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
