#!/bin/sh
set -eu

if [ "$VERSION" = openmp ]; then
    echo "[INFO] streamcluster uses pthreads."
    VERSION=pthreads
fi
BUILD_DIR="$PARSECDIR/streamcluster/build/$PLATFORM/$USAGE"
OBJ_DIR="$BUILD_DIR/obj/$VERSION"
mkdir -p "$OBJ_DIR"
cp -R src/. "$OBJ_DIR/"
"$MAKE" -C "$OBJ_DIR" clean version="$VERSION"
"$MAKE" -C "$OBJ_DIR" -j"$JOBS" version="$VERSION"
"$MAKE" -C "$OBJ_DIR" install version="$VERSION"
test -x "$BUILD_DIR/bin/streamcluster-$VERSION"
