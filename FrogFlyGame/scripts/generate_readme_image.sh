#!/usr/bin/env bash
# 使用 replicate-image 生成 README 展示图（需 REPLICATE_API_TOKEN）
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/docs/game-preview.png"
CLI="${REPLICATE_IMAGE_CMD:-replicate-image}"
QUALITY="${REPLICATE_IMAGE_QUALITY:-medium}"

if ! command -v "$CLI" >/dev/null 2>&1; then
  echo "未找到 $CLI，请安装 screenshot_cli: pip install -e /path/to/screenshot_cli"
  exit 1
fi

if [[ -z "${REPLICATE_API_TOKEN:-}" ]]; then
  echo "请设置 REPLICATE_API_TOKEN"
  exit 1
fi

mkdir -p "$(dirname "$OUT")"

"$CLI" \
  "Cute iOS mobile game screenshot, cartoon frog on lily pad shooting tongue at flies, pond water mountains blue sky, casual arcade game HUD with timer and score at top, bright flat illustration style, portrait phone game mockup, whimsical and playful, no readable text" \
  "$QUALITY" \
  "$OUT" \
  --aspect-ratio 2:3

echo "Saved: $OUT"
