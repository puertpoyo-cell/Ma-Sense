"""App Store Connect API로 App Store 버전에 빌드를 붙이고 심사 메모를 넣은 뒤 심사에 다시 제출한다
(.github/workflows/asc-submit.yml에서만 돈다).

- 심사 메모 ← docs/APP_STORE.md 5절의 ``` 블록
- 빌드가 아직 처리 중이면 VALID가 될 때까지 기다린다 (최대 25분)
- 반려 뒤 남은 제출(UNRESOLVED_ISSUES)이 있으면 그것을 다시 제출하고, 없으면 새로 만든다
- 출시 방식(예약 자동 출시)은 건드리지 않고 읽어서 찍기만 한다

저장소가 공개라 로그에는 상태만 찍는다. 키·연락처는 찍지 않는다.
"""
import os
import re
import sys
import time

sys.path.insert(0, os.path.dirname(__file__))
import asc_beta  # noqa: E402  (토큰·호출은 asc_beta와 같다)


def call(*args, **kwargs):
    # 빌드 처리를 기다리는 동안 10분짜리 토큰이 끝나므로 부를 때마다 새로 만든다
    asc_beta.TOKEN = asc_beta.token()
    return asc_beta.call(*args, **kwargs)

APP_ID = os.environ["APP_ID"]
VERSION = os.environ["VERSION"]
BUILD = os.environ["BUILD"]
SUBMIT = os.environ.get("SUBMIT", "false") == "true"


def review_notes():
    text = open("docs/APP_STORE.md", encoding="utf-8").read()
    section = text.split("## 5. 심사 메모", 1)[1]
    notes = re.search(r"```\n(.*?)\n```", section, re.S).group(1).strip()
    assert len(notes) <= 4000, len(notes)
    return notes


def find_build():
    for attempt in range(50):
        status, found = call("GET", f"/v1/builds?filter[app]={APP_ID}&filter[version]={BUILD}"
                                    f"&filter[preReleaseVersion.version]={VERSION}&fields[builds]=version,processingState&limit=5")
        builds = found.get("data", [])
        state = builds[0]["attributes"].get("processingState") if builds else None
        print(f"빌드 {VERSION} ({BUILD}): {state or '없음'} (상태 {status})")
        if state == "VALID":
            return builds[0]["id"]
        if state in ("FAILED", "INVALID"):
            return None
        time.sleep(30)
    return None


def main():
    notes = review_notes()
    status, versions = call("GET", f"/v1/apps/{APP_ID}/appStoreVersions?filter[platform]=IOS"
                                   f"&filter[versionString]={VERSION}&limit=5")
    version = next(iter(versions.get("data", [])), None)
    if not version:
        print(f"App Store 버전 {VERSION}을 찾지 못했습니다 (상태 {status})")
        return 1
    version_id = version["id"]
    a = version["attributes"]
    print(f"버전 {VERSION}: {a.get('appStoreState') or a.get('appVersionState')}, 출시 {a.get('releaseType')} {a.get('earliestReleaseDate')}")

    build_id = find_build()
    if not build_id:
        print("빌드가 준비되지 않았습니다")
        return 1

    # 1. 빌드 붙이기
    status, _ = call("PATCH", f"/v1/appStoreVersions/{version_id}/relationships/build",
                     {"data": {"type": "builds", "id": build_id}})
    print(f"버전에 빌드 {BUILD} 붙이기: {status}")
    if status >= 300:
        return 1

    # 2. 심사 메모
    status, detail = call("GET", f"/v1/appStoreVersions/{version_id}/appStoreReviewDetail")
    detail_id = (detail.get("data") or {}).get("id")
    if not detail_id:
        print(f"심사 정보를 찾지 못했습니다 (상태 {status})")
        return 1
    status, _ = call("PATCH", f"/v1/appStoreReviewDetails/{detail_id}",
                     {"data": {"type": "appStoreReviewDetails", "id": detail_id, "attributes": {"notes": notes}}})
    print(f"심사 메모: {status}")
    if status >= 300:
        return 1

    if not SUBMIT:
        print("심사 제출은 하지 않았습니다 (submit=false)")
        return 0

    # 3. 심사 제출
    status, subs = call("GET", f"/v1/reviewSubmissions?filter[app]={APP_ID}&filter[platform]=IOS"
                               "&filter[state]=UNRESOLVED_ISSUES,READY_FOR_REVIEW&limit=10")
    existing = subs.get("data", [])
    for sub in existing:
        print(f"기존 제출: {sub['attributes'].get('state')}")
    if existing:
        sub_id = existing[0]["id"]
    else:
        status, created = call("POST", "/v1/reviewSubmissions", {"data": {
            "type": "reviewSubmissions", "attributes": {"platform": "IOS"},
            "relationships": {"app": {"data": {"type": "apps", "id": APP_ID}}}}})
        print(f"새 제출 만들기: {status}")
        sub_id = (created.get("data") or {}).get("id")
        if not sub_id:
            return 1
        status, _ = call("POST", "/v1/reviewSubmissionItems", {"data": {
            "type": "reviewSubmissionItems",
            "relationships": {"reviewSubmission": {"data": {"type": "reviewSubmissions", "id": sub_id}},
                              "appStoreVersion": {"data": {"type": "appStoreVersions", "id": version_id}}}}})
        print(f"제출에 버전 넣기: {status}")
        if status >= 300:
            return 1

    status, items = call("GET", f"/v1/reviewSubmissions/{sub_id}/items?limit=10")
    for item in items.get("data", []):
        state = item["attributes"].get("state")
        print(f"제출 항목: {state}")
        if state == "REJECTED":
            # 반려된 항목은 고쳤다고 표시(resolved)해야 다시 제출된다. 안 되면 빼고 새로 넣는다
            status, _ = call("PATCH", f"/v1/reviewSubmissionItems/{item['id']}", {"data": {
                "type": "reviewSubmissionItems", "id": item["id"], "attributes": {"resolved": True}}})
            print(f"반려 항목 해결 표시: {status}")
            if status >= 300:
                status, _ = call("PATCH", f"/v1/reviewSubmissionItems/{item['id']}", {"data": {
                    "type": "reviewSubmissionItems", "id": item["id"], "attributes": {"removed": True}}})
                print(f"반려 항목 빼기: {status}")
                status, _ = call("POST", "/v1/reviewSubmissionItems", {"data": {
                    "type": "reviewSubmissionItems",
                    "relationships": {"reviewSubmission": {"data": {"type": "reviewSubmissions", "id": sub_id}},
                                      "appStoreVersion": {"data": {"type": "appStoreVersions", "id": version_id}}}}})
                print(f"버전 다시 넣기: {status}")

    status, done = call("PATCH", f"/v1/reviewSubmissions/{sub_id}", {"data": {
        "type": "reviewSubmissions", "id": sub_id, "attributes": {"submitted": True}}})
    print(f"심사 제출: {status} {(done.get('data') or {}).get('attributes', {}).get('state')}")
    if status >= 300:
        return 1

    status, versions = call("GET", f"/v1/appStoreVersions/{version_id}")
    a = (versions.get("data") or {}).get("attributes", {})
    print(f"제출 뒤 버전: {a.get('appStoreState') or a.get('appVersionState')}, 출시 {a.get('releaseType')} {a.get('earliestReleaseDate')}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
