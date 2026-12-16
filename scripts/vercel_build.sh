#!/usr/bin/env bash
set -euo pipefail

if ! command -v flutter >/dev/null 2>&1; then
  echo "Installing Flutter SDK for Vercel..."
  FLUTTER_DIR="/tmp/flutter"
  if [ ! -d "$FLUTTER_DIR" ]; then
    git clone https://github.com/flutter/flutter.git -b stable --depth 1 "$FLUTTER_DIR"
  fi
  export PATH="$FLUTTER_DIR/bin:$PATH"
fi

REPO_SLUG="${GITHUB_REPOSITORY:-sanjide003/Std}"
WEB_URL="${WEB_APP_URL:-https://ibadia.vercel.app}"
APK_URL="${ANDROID_APK_URL:-https://github.com/${REPO_SLUG}/releases/download/latest/Ibadia.apk}"
MANIFEST_URL="${UPDATE_MANIFEST_URL:-https://github.com/${REPO_SLUG}/releases/download/latest/version.json}"
RAW_VER=$(grep -E '^version:' pubspec.yaml | awk '{print $2}')
APP_VER="${RAW_VER%%+*}"
BUILD_NUM="${APP_BUILD_NUMBER:-${RAW_VER#*+}}"
COMMIT_SHA="${VERCEL_GIT_COMMIT_SHA:-}"

flutter --version
flutter pub get
flutter build web --release \
  --dart-define=QURAN_API_KEY="${QURAN_API_KEY:-}" \
  --dart-define=WEB_APP_URL="${WEB_URL}" \
  --dart-define=ANDROID_APK_URL="${APK_URL}" \
  --dart-define=UPDATE_MANIFEST_URL="${MANIFEST_URL}" \
  --dart-define=APP_BUILD_NUMBER="${BUILD_NUM}" \
  --dart-define=APP_COMMIT="${COMMIT_SHA}"

cat > build/web/app_version.json <<EOF
{
  "version": "${APP_VER}",
  "buildNumber": ${BUILD_NUM},
  "commit": "${COMMIT_SHA}",
  "apkUrl": "${APK_URL}",
  "updatedAt": "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
}
EOF

# If GITHUB_TOKEN is configured on Vercel, mirror the latest APK + version.json publicly under /downloads/
GH_AUTH="${GITHUB_TOKEN:-${GH_TOKEN:-}}"
if [ -n "${GH_AUTH}" ]; then
  echo "Mirroring latest Android release assets into build/web/downloads/..."
  mkdir -p build/web/downloads
  RELEASE_JSON=$(curl -fsSL -H "Authorization: Bearer ${GH_AUTH}" -H "Accept: application/vnd.github+json" \
    "https://api.github.com/repos/${REPO_SLUG}/releases/tags/latest" || true)
  if [ -n "${RELEASE_JSON}" ]; then
    python3 - <<'PY' "${RELEASE_JSON}" "${GH_AUTH}" "${WEB_URL}"
import json, sys, urllib.request

release = json.loads(sys.argv[1])
token = sys.argv[2]
web_url = sys.argv[3].rstrip("/")
assets = {a["name"]: a["url"] for a in release.get("assets", [])}

def download_asset(api_url, dest):
    req = urllib.request.Request(
        api_url,
        headers={
            "Authorization": f"Bearer {token}",
            "Accept": "application/octet-stream",
            "User-Agent": "Ibadia-Vercel-Mirror",
        },
    )
    with urllib.request.urlopen(req, timeout=120) as resp, open(dest, "wb") as out:
        while True:
            chunk = resp.read(65536)
            if not chunk:
                break
            out.write(chunk)

if "version.json" in assets and "Ibadia.apk" in assets:
    download_asset(assets["version.json"], "build/web/downloads/version.json")
    download_asset(assets["Ibadia.apk"], "build/web/downloads/Ibadia.apk")
    with open("build/web/downloads/version.json", "r", encoding="utf-8") as f:
        meta = json.load(f)
    meta["apkUrl"] = f"{web_url}/downloads/Ibadia.apk"
    with open("build/web/downloads/version.json", "w", encoding="utf-8") as f:
        json.dump(meta, f, indent=2)
    print("Mirrored Ibadia.apk and version.json to build/web/downloads/")
else:
    print("Release assets not found for mirroring; skipping.")
PY
  fi
fi
