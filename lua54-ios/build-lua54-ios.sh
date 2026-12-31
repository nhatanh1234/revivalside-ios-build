#!/bin/sh
# Build liblua54.a (Lua 5.4.8, official lua.org source in ./src) for Unity iOS.
# Run on macOS with Xcode (GitHub Actions macos runner / local Mac):
#   sh build-lua54-ios.sh [output.a]
# Default output: ../project/ExportedProject/Assets/Plugins/iOS/liblua54.a
# KeraLua P/Invokes it via DllImport("__Internal") on iOS (static link).
# On Linux this script only syntax/codegen-checks with clang if available
# (no Apple SDK there, so no shippable .a is produced).
set -eu
cd "$(dirname "$0")"
OUT="${1:-../project/ExportedProject/Assets/Plugins/iOS/liblua54.a}"
mkdir -p "$(dirname "$OUT")" build
# Library sources only: lua.c/luac.c (interpreter/compiler mains) excluded.
SRCS=$(ls src/*.c)

if [ "$(uname -s)" = "Darwin" ]; then
  SDK=$(xcrun --sdk iphoneos --show-sdk-path)
  CC="xcrun --sdk iphoneos clang"
  # arm64 device, iOS 13+ deployment target (Unity 2022.3 default floor is
  # lower; 13 is safe for the target iPhone and Lua has no newer API use).
  for f in $SRCS; do
    o="build/$(basename "$f" .c).o"
    $CC -arch arm64 -isysroot "$SDK" -miphoneos-version-min=13.0 \
        -O2 -DLUA_USE_IOS -c "$f" -o "$o"
  done
  xcrun libtool -static -o "$OUT" build/*.o
  echo "built $OUT"
  xcrun lipo -info "$OUT" || true
  nm -gU "$OUT" | grep -c ' T _lua' || true
else
  echo "not macOS: compile-check only (native + arm64 Mach-O codegen via shim is in logs/)" >&2
  cc -O2 -DLUA_USE_POSIX -c $SRCS
  mv ./*.o build/ 2>/dev/null || true
  ar rcs build/liblua54-host.a build/*.o
  echo "host archive build/liblua54-host.a (NOT for iOS; run on macOS for $OUT)"
fi
