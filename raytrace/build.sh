#!/bin/sh
set -eu
BUILD_DIR="$PARSECDIR/raytrace/build/$PLATFORM/$USAGE"
OBJ_DIR="$BUILD_DIR/obj/$VERSION"
export CXXFLAGS="$CXXFLAGS -fexceptions -fno-strict-aliasing -fno-align-labels -DNDEBUG -D_MM_NO_ALIGN_CHECK"
mkdir -p "$OBJ_DIR"
cp -R src/. "$OBJ_DIR/"
cmake -S "$OBJ_DIR" -B "$OBJ_DIR" -G 'Unix Makefiles' \
    -DCMAKE_INSTALL_PREFIX="$BUILD_DIR" \
    -DCMAKE_C_COMPILER="$CC" -DCMAKE_CXX_COMPILER="$CXX" \
    -DCMAKE_CXX_FLAGS="$CXXFLAGS" -DUSE_PBOS=1 -DNEED_ARB_WRAPPERS=0 -Wno-dev
"$MAKE" -C "$OBJ_DIR" -j"$JOBS"
"$MAKE" -C "$OBJ_DIR" install
for binary in "$BUILD_DIR"/bin/*; do
    case "$binary" in *-pthreads|*-openmp) continue ;; esac
    mv "$binary" "$binary-$VERSION"
done
test -x "$BUILD_DIR/bin/rtview-$VERSION"
