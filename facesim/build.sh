#!/bin/sh
set -eu

if [ "$VERSION" = openmp ]; then
    echo "[INFO] facesim uses pthreads."
    VERSION=pthreads
fi
BUILD_DIR="$PARSECDIR/facesim/build/$PLATFORM/$USAGE"
OBJ_DIR="$BUILD_DIR/obj/$VERSION"
export CXXFLAGS="$CXXFLAGS -fexceptions"
export PHYSBAM="$BUILD_DIR/obj/$VERSION"
rm -rf "$OBJ_DIR"
mkdir -p "$OBJ_DIR"
cp -R src/. "$OBJ_DIR/"
"$MAKE" -C "$OBJ_DIR" -j"$JOBS" version="$VERSION"
"$MAKE" -C "$OBJ_DIR" install version="$VERSION"
test -x "$BUILD_DIR/bin/facesim-$VERSION"
