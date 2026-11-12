#!/bin/sh
set -eu
BUILD_DIR="$PARSECDIR/x264/build/$PLATFORM/$USAGE"
OBJ_DIR="$BUILD_DIR/obj/$VERSION"
# Keep the original workaround for runtime failures at higher optimization levels.
export CFLAGS="$CFLAGS -O0"
export CXXFLAGS="$CXXFLAGS -O0"
# x264 links through LDFLAGS and does not consume LIBS.
export LDFLAGS="$LDFLAGS $LIBS"
mkdir -p "$OBJ_DIR"
cp -R src/. "$OBJ_DIR/"
cd "$OBJ_DIR"
rm -f .depend
set -- "--prefix=$BUILD_DIR" --enable-pthread
if [ "$PLATFORM" = rv64 ]; then
    set -- "$@" --host=riscv64-unknown-linux-gnu
elif ! command -v yasm >/dev/null 2>&1; then
    echo "[INFO] yasm not found; building x264 without x86 assembly."
    set -- "$@" --disable-asm
fi
./configure "$@"
"$MAKE" clean
"$MAKE" -j"$JOBS" version="$VERSION"
"$MAKE" install version="$VERSION"
mv "$BUILD_DIR/bin/x264" "$BUILD_DIR/bin/x264-$VERSION"
test -x "$BUILD_DIR/bin/x264-$VERSION"
