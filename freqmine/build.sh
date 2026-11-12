#!/bin/sh
set -eu

if [ "$VERSION" = pthreads ]; then
    echo "[INFO] freqmine uses OpenMP."
    VERSION=openmp
fi
export CXXFLAGS="$CXXFLAGS -fopenmp -fno-openacc"
BUILD_DIR="$PARSECDIR/freqmine/build/$PLATFORM/$USAGE"
OBJ_DIR="$BUILD_DIR/obj/$VERSION"
mkdir -p "$OBJ_DIR"
cp -R src/. "$OBJ_DIR/"
"$MAKE" -C "$OBJ_DIR" clean version="$VERSION"
"$MAKE" -C "$OBJ_DIR" -j"$JOBS" version="$VERSION"
"$MAKE" -C "$OBJ_DIR" install version="$VERSION"
test -x "$BUILD_DIR/bin/freqmine-$VERSION"
