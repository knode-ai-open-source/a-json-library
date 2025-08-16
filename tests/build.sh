#!/usr/bin/env bash
set -euo pipefail

# --- parse optional variant=... (default: debug) ---
VRAW="debug"
if [[ $# -gt 0 && "$1" == variant=* ]]; then
  VRAW="${1#variant=}"
  shift
fi

case "$VRAW" in
  debug|memory|coverage|static|shared) ;;
  help|-h|--help)
    echo "Usage: ./build.sh [variant=debug|memory|coverage|static|shared] [extra CMake args]"
    exit 0;;
  *) echo "Unknown variant: '$VRAW'"; echo "Try: variant=debug|memory|coverage|static|shared"; exit 1;;
esac

# Map hyphen→underscore for CMake's cache vars
VAR_CMAKE="${VRAW//-/_}"

# --- banner + quick explanations ---
cat <<EOF
▶ Building tests with variant: ${VRAW}
  variants:
    debug         – Debug build (no memory instrumentation)
    memory        – Debug with _AML_DEBUG_ memory profiling
    coverage      – Debug with code-coverage flags
    static        – Release, link static library
    shared        – Release, link shared library
  tip: pass extra CMake args after the variant, e.g. -DCMAKE_PREFIX_PATH=/usr/local
EOF

# --- choose a reasonable -j ---
if command -v nproc >/dev/null 2>&1; then
  JOBS="$(nproc)"
elif command -v getconf >/dev/null 2>&1; then
  JOBS="$(getconf _NPROCESSORS_ONLN || echo 4)"
elif command -v sysctl >/dev/null 2>&1; then
  JOBS="$(sysctl -n hw.ncpu || echo 4)"
else
  JOBS=4
fi

# --- configure, build, run ---
rm -rf build
mkdir -p build
cd build

cmake .. \
  -DA_BUILD_VARIANT="${VAR_CMAKE}" \
  "$@"

cmake --build . -j "${JOBS}"

# run the test binary (also works without CTest)
./test_ajson
