#!/usr/bin/env bash
# D3-7=A — Flutter Web release build (vendor deferred).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
API_BASE="${MURU_API_BASE:-http://localhost:8080}"
cd "$ROOT/apps/household_web"
flutter pub get
flutter build web --release --dart-define="MURU_API_BASE=$API_BASE"
echo "Built: $ROOT/apps/household_web/build/web"
