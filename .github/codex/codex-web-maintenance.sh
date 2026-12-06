#!/usr/bin/env bash
set -euo pipefail

echo "=== drm-harness [maintenance] Verifying environment ==="
python --version
poetry --version || true
ls -la
echo "=== drm-harness [maintenance] Done ==="
