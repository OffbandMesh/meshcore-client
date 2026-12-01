#!/usr/bin/env bash
# Run a flutter build, and re-run it only when it failed in the native-assets
# step (#1347). Package build hooks (sqlite3, llamadart) download prebuilt
# libraries during the build; a bad or broken download fails the whole build
# with "Building native assets failed" although the code is fine. Any other
# failure is returned at once, unretried.
#
# Usage: flutter-build-retry.sh <command> [args...]
# FLUTTER_BUILD_ATTEMPTS sets the total number of attempts (default 3).
set -uo pipefail

attempts="${FLUTTER_BUILD_ATTEMPTS:-3}"
marker='Building native assets failed'
log="$(mktemp)"
trap 'rm -f "${log}"' EXIT

status=1
for ((i = 1; i <= attempts; i++)); do
  "$@" 2>&1 | tee "${log}"
  status=${PIPESTATUS[0]}
  if [ "${status}" -eq 0 ]; then
    exit 0
  fi
  if ! grep -qF "${marker}" "${log}"; then
    exit "${status}"
  fi
  if [ "${i}" -lt "${attempts}" ]; then
    echo "::warning::Native assets failed on attempt ${i} of ${attempts}; building again (#1347)."
  fi
done

echo "::error::Native assets failed on all ${attempts} attempts (#1347)."
exit "${status}"
