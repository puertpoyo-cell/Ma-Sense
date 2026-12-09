"""App Store Connect API로 스토어 스크린샷을 올린다 (.github/workflows/asc-screenshots.yml에서만 돈다).

- iPhone 6장(store/*.png, 1320x2868) → 표시 종류 APP_IPHONE_67 (6.9인치 칸)
- Apple Watch 4장(watch/*.png, 410x502) → APP_WATCH_ULTRA
- 올릴 곳: 아직 제출하지 않은 iOS 앱 스토어 버전(없으면 VERSION으로 새로 만든다)의 LOCALE 현지화
- 같은 칸에 있던 스크린샷은 지우고 파일 이름 순서대로 새로 올린다

저장소가 공개라 로그에는 상태만 찍는다. 키는 찍지 않는다. 인증은 asc_beta.py와 같다.
"""
import glob
import hashlib
import json
import os
import re
import sys
import time
import urllib.error
import urllib.request

import jwt  # PyJWT

API = "https://api.appstoreconnect.apple.com"
APP_ID = os.environ["APP_ID"]
VERSION = os.environ.get("VERSION", "1.0")
LOCALE = os.environ.get("LOCALE", "ko")
SETS = [("APP_IPHONE_67", "store/*.png"), ("APP_WATCH_ULTRA", "watch/*.png")]
EDITABLE = {"PREPARE_FOR_SUBMISSION", "DEVELOPER_REJECTED", "REJECTED", "METADATA_REJECTED", "INVALID_BINARY"}


def private_key():
    body = re.sub(r"-----[A-Z ]+-----|\s", "", os.environ["PRIVATE_KEY"])
    lines = "\n".join(body[i:i + 64] for i in range(0, len(body), 64))
    return f"-----BEGIN PRIVATE KEY-----\n{lines}\n-----END PRIVATE KEY-----\n"


def token():
    now = int(time.time())
    return jwt.encode(
        {"iss": os.environ["ISSUER_ID"], "iat": now, "exp": now + 1100, "aud": "appstoreconnect-v1"},
        private_key(), algorithm="ES256", headers={"kid": os.environ["KEY_ID"]},
    )


TOKEN = token()


def call(method, path, body=None, retry=True):
    # 2026-12-09 첫 실행에서 같은 토큰으로 가끔 401이 나왔다. 한 번 쉬고 다시 묻는다
    status, found = _call(method, path, body)
    if status == 401 and retry:
        time.sleep(3)
        status, found = _call(method, path, body)
    return status, found


def _call(method, path, body=None):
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


def editable_version():
    status, found = call("GET", f"/v1/apps/{APP_ID}/appStoreVersions?filter[platform]=IOS&limit=20"
                                "&fields[appStoreVersions]=versionString,appStoreState")
    for version in found.get("data", []):
        state = version["attributes"].get("appStoreState")
        if state in EDITABLE:
            print(f"버전 {version['attributes'].get('versionString')} ({state})에 올립니다")
            return version["id"]
    status, made = call("POST", "/v1/appStoreVersions", {"data": {
        "type": "appStoreVersions", "attributes": {"platform": "IOS", "versionString": VERSION},
        "relationships": {"app": {"data": {"type": "apps", "id": APP_ID}}}}})
    print(f"수정할 수 있는 버전이 없어 {VERSION}을 새로 만들었습니다: {status}")
    return (made.get("data") or {}).get("id")


def localization(version_id):
    status, found = call("GET", f"/v1/appStoreVersions/{version_id}/appStoreVersionLocalizations?limit=50")
    locales = [l["attributes"].get("locale") for l in found.get("data", [])]
    print(f"현지화: {locales}")
    for loc in found.get("data", []):
        if loc["attributes"].get("locale", "").lower().startswith(LOCALE.lower()):
            return loc["id"]
    return None


def screenshot_set(loc_id, display_type):
    status, found = call("GET", f"/v1/appStoreVersionLocalizations/{loc_id}/appScreenshotSets?limit=50")
    for s in found.get("data", []):
        if s["attributes"].get("screenshotDisplayType") == display_type:
            return s["id"]
    status, made = call("POST", "/v1/appScreenshotSets", {"data": {
        "type": "appScreenshotSets", "attributes": {"screenshotDisplayType": display_type},
        "relationships": {"appStoreVersionLocalization": {"data": {"type": "appStoreVersionLocalizations", "id": loc_id}}}}})
    return (made.get("data") or {}).get("id")


def upload(set_id, path):
    data = open(path, "rb").read()
    status, made = call("POST", "/v1/appScreenshots", {"data": {
        "type": "appScreenshots", "attributes": {"fileName": os.path.basename(path), "fileSize": len(data)},
        "relationships": {"appScreenshotSet": {"data": {"type": "appScreenshotSets", "id": set_id}}}}})
    shot = made.get("data")
    if not shot:
        return None
    for op in shot["attributes"].get("uploadOperations", []):
        chunk = data[op["offset"]:op["offset"] + op["length"]]
        request = urllib.request.Request(op["url"], data=chunk, method=op["method"])
        for header in op.get("requestHeaders", []):
            request.add_header(header["name"], header["value"])
        with urllib.request.urlopen(request, timeout=120):
            pass
    status, _ = call("PATCH", f"/v1/appScreenshots/{shot['id']}", {"data": {
        "type": "appScreenshots", "id": shot["id"],
        "attributes": {"uploaded": True, "sourceFileChecksum": hashlib.md5(data).hexdigest()}}})
    return shot["id"] if status < 300 else None


def wait_done(shot_ids):
    pending = set(shot_ids)
    failed = []
    for _ in range(40):
        for shot_id in list(pending):
            status, found = call("GET", f"/v1/appScreenshots/{shot_id}?fields[appScreenshots]=fileName,assetDeliveryState")
            attrs = (found.get("data") or {}).get("attributes", {})
            state = (attrs.get("assetDeliveryState") or {}).get("state")
            if state == "COMPLETE":
                pending.discard(shot_id)
            elif state == "FAILED":
                pending.discard(shot_id)
                errors = [e.get("description") for e in (attrs.get("assetDeliveryState") or {}).get("errors") or []]
                failed.append((attrs.get("fileName"), errors))
        if not pending:
            break
        time.sleep(6)
    return pending, failed


def main():
    version_id = editable_version()
    if not version_id:
        return 1
    loc_id = localization(version_id)
    if not loc_id:
        print(f"'{LOCALE}' 현지화가 없습니다")
        return 1
    bad = False
    for display_type, pattern in SETS:
        files = sorted(glob.glob(pattern))
        if not files:
            print(f"{display_type}: 올릴 파일이 없습니다 ({pattern})")
            bad = True
            continue
        set_id = screenshot_set(loc_id, display_type)
        if not set_id:
            print(f"{display_type}: 칸을 만들지 못했습니다")
            bad = True
            continue
        status, old = call("GET", f"/v1/appScreenshotSets/{set_id}/appScreenshots?limit=50")
        for shot in old.get("data", []):
            call("DELETE", f"/v1/appScreenshots/{shot['id']}")
        print(f"{display_type}: 있던 {len(old.get('data', []))}장 지움")
        ids = [upload(set_id, f) for f in files]
        uploaded = [i for i in ids if i]
        pending, failed = wait_done(uploaded)
        print(f"{display_type}: {len(files)}장 중 {len(uploaded) - len(pending) - len(failed)}장 처리 완료, 실패 {failed}, 처리 중 {len(pending)}")
        if uploaded:
            call("PATCH", f"/v1/appScreenshotSets/{set_id}/relationships/appScreenshots",
                 {"data": [{"type": "appScreenshots", "id": i} for i in uploaded]})
        bad |= len(uploaded) < len(files) or bool(failed)
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
