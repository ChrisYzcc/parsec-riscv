#!/bin/sh
set -eu
BUILD_DIR="$PARSECDIR/bodytrack/build/$PLATFORM/$USAGE"
OBJ_DIR="$BUILD_DIR/obj/$VERSION"
export CXXFLAGS="$CXXFLAGS -fexceptions"
mkdir -p "$OBJ_DIR"
cp -R src/. "$OBJ_DIR/"
cd "$OBJ_DIR"
autoreconf -fiv
set -- "--prefix=$BUILD_DIR" --disable-openmp --enable-threads
if [ "$VERSION" = openmp ]; then
    set -- "--prefix=$BUILD_DIR" --disable-threads --enable-openmp
fi
if [ "$PLATFORM" = rv64 ]; then
    set -- "$@" "--host=$($CC -dumpmachine)"
fi
./configure "$@"
if [ "${USE_STATIC:-yes}" = yes ]; then
    LDFLAGS="$LDFLAGS -all-static"
fi
"$MAKE" clean LDFLAGS="$LDFLAGS"
"$MAKE" -j"$JOBS" LDFLAGS="$LDFLAGS"
"$MAKE" install LDFLAGS="$LDFLAGS"
mv "$BUILD_DIR/bin/bodytrack" "$BUILD_DIR/bin/bodytrack-$VERSION"
test -x "$BUILD_DIR/bin/bodytrack-$VERSION"
