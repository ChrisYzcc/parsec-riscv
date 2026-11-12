#!/bin/sh
set -eu

BUILD_DIR="$PARSECDIR/blackscholes/build/$PLATFORM/$USAGE"
OBJ_DIR="$BUILD_DIR/obj/$VERSION"
mkdir -p "$OBJ_DIR"
cp -R src/. "$OBJ_DIR/"
"$MAKE" -C "$OBJ_DIR" clean version="$VERSION"
"$MAKE" -C "$OBJ_DIR" -j"$JOBS" version="$VERSION"
"$MAKE" -C "$OBJ_DIR" install version="$VERSION"
test -x "$BUILD_DIR/bin/blackscholes-$VERSION"
