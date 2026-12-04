#!/usr/bin/env bash
# Boda용 rhwp core 패키지(@boda/rhwp-core)를 만든다.
#   원 저장소의 @rhwp/core 와 같은 방법(wasm-pack --target web --release)으로 빌드하고
#   이름·판만 바꾼다. 원 저장소 파일은 고치지 않는다(upstream 위로 rebase할 때 충돌이 없게).
#
# 사용: bash boda/pack.sh <boda 판 번호>   예) bash boda/pack.sh 0  → @boda/rhwp-core@0.9.1-boda.0
#       SKIP_BUILD=1 이면 이미 만든 pkg-boda/ 를 그대로 묶는다.
# 결과: boda/dist/boda-rhwp-core-<판>.tgz
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
N="${1:?boda 판 번호를 주세요 (예: 0)}"
OUT="pkg-boda"
UPSTREAM_VERSION=$(grep '^version' Cargo.toml | head -1 | sed 's/.*"\(.*\)".*/\1/')
VERSION="${UPSTREAM_VERSION}-boda.${N}"

if [ "${SKIP_BUILD:-0}" != "1" ]; then
  rm -f "${OUT}"/*-opt.wasm
  sh scripts/wasm-pack-locked.sh --target web --release --out-dir "${OUT}"
fi

for f in rhwp.js rhwp.d.ts rhwp_bg.wasm rhwp_bg.wasm.d.ts; do
  [ -f "${OUT}/${f}" ] || { echo "${OUT}/${f} 없음" >&2; exit 1; }
done

STAGE="$(mktemp -d)"
trap 'rm -rf "${STAGE}"' EXIT
cp "${OUT}"/rhwp.js "${OUT}"/rhwp.d.ts "${OUT}"/rhwp_bg.wasm "${OUT}"/rhwp_bg.wasm.d.ts "${STAGE}/"
cp LICENSE "${STAGE}/LICENSE"
python3 scripts/prepare_release_notices.py "${STAGE}/notices" 2>/dev/null || python scripts/prepare_release_notices.py "${STAGE}/notices"
COMMIT=$(git rev-parse HEAD)

cat > "${STAGE}/README.md" <<MD
# @boda/rhwp-core

[rhwp](https://github.com/edwardkim/rhwp) (MIT, Edward Kim) 의 HWP/HWPX 엔진을 Boda 보기 부품용으로 빌드한 것이다.
원본: https://github.com/edwardkim/rhwp (v${UPSTREAM_VERSION})
포크: https://github.com/bichonduck/rhwp (브랜치 boda, 커밋 ${COMMIT})
API는 @rhwp/core ${UPSTREAM_VERSION} 과 같다. 라이선스와 제3자 고지는 LICENSE, notices/ 를 본다.
MD

cat > "${STAGE}/package.json" <<JSON
{
  "name": "@boda/rhwp-core",
  "version": "${VERSION}",
  "description": "rhwp HWP/HWPX engine (MIT) built for Boda from bichonduck/rhwp@${COMMIT}",
  "type": "module",
  "main": "rhwp.js",
  "types": "rhwp.d.ts",
  "files": ["rhwp_bg.wasm", "rhwp.js", "rhwp.d.ts", "rhwp_bg.wasm.d.ts", "README.md", "LICENSE", "notices/**"],
  "repository": { "type": "git", "url": "git+https://github.com/bichonduck/rhwp.git" },
  "license": "MIT",
  "author": "Edward Kim",
  "sideEffects": ["./snippets/*"]
}
JSON

mkdir -p boda/dist
(cd "${STAGE}" && npm pack --pack-destination "${ROOT}/boda/dist" >/dev/null)
echo "boda/dist/boda-rhwp-core-${VERSION}.tgz (커밋 ${COMMIT})"
