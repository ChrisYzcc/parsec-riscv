#!/bin/sh
set -eu
BUILD_DIR="$PARSECDIR/vips/build/$PLATFORM/$USAGE"
OBJ_DIR="$BUILD_DIR/obj/$VERSION"
export CXXFLAGS="$CXXFLAGS -fexceptions"
mkdir -p "$OBJ_DIR"
cp -a src/. "$OBJ_DIR/"
cd "$OBJ_DIR"
# Install missing libtool/Automake support files without regenerating configure.
libtoolize --copy --force
for auxiliary in compile missing depcomp; do
    cp "$(automake --print-libdir)/$auxiliary" .
done
# The release ships generated build rules. Disable their maintainer rebuilds.
make_vips() {
    "$MAKE" "$@" ACLOCAL=: AUTOCONF=: AUTOHEADER=: AUTOMAKE=: LDFLAGS="$LDFLAGS"
}
# Use the bundled configure script; regeneration requires obsolete gtk-doc macros.
set -- "--prefix=$BUILD_DIR" --disable-shared --disable-gtk-doc \
    --without-fftw3 --without-magick --without-liboil --without-lcms \
    --without-OpenEXR --without-matio --without-pangoft2 --without-tiff \
    --without-jpeg --without-zip --without-png --without-libexif \
    --without-python --without-x --without-v4l --enable-static --enable-threads
if [ "$PLATFORM" = rv64 ]; then
    set -- "$@" "--host=$($CC -dumpmachine)" --with-libffi --with-libpcre2
    # Supply only target flags. Host pkg-config paths must not enter a cross build.
    export PKG_CONFIG_LIBDIR="$GLIB_RV_DIR/lib/pkgconfig:$LIBXML2_RV_DIR/lib/pkgconfig:$LIBFFI_RV_DIR/lib/pkgconfig:$PCRE2_RV_DIR/lib/pkgconfig:$ZLIB_RV_DIR/lib/pkgconfig"
    export PKG_CONFIG_PATH=
    export REQUIRED_CFLAGS="-I$GLIB_RV_DIR/include/glib-2.0 -I$GLIB_RV_DIR/lib/glib-2.0/include -I$LIBXML2_RV_DIR/include/libxml2"
    export REQUIRED_LIBS="-lgmodule-2.0 -lgobject-2.0 -lglib-2.0 -lxml2 -lz -lffi -lpcre2-8 -ldl -lm -pthread"
    export GTHREAD_CFLAGS="-I$GLIB_RV_DIR/include/glib-2.0 -I$GLIB_RV_DIR/lib/glib-2.0/include"
    export GTHREAD_LIBS="-lgthread-2.0 -lglib-2.0 -pthread"
    export LIBFFI_CFLAGS="-I$LIBFFI_RV_DIR/include" LIBFFI_LIBS=-lffi
    export PCRE2_CFLAGS="-I$PCRE2_RV_DIR/include" PCRE2_LIBS=-lpcre2-8
elif [ "${USE_STATIC:-yes}" = yes ]; then
    # Static archives need transitive pkg-config dependencies as well.
    export REQUIRED_LIBS="$(pkg-config --static --libs glib-2.0 gmodule-2.0 libxml-2.0 gobject-2.0)"
    export GTHREAD_LIBS="$(pkg-config --static --libs gthread-2.0)"
fi
./configure "$@"
if [ "${USE_STATIC:-yes}" = yes ]; then
    LDFLAGS="$LDFLAGS -all-static"
fi
make_vips clean
make_vips -j"$JOBS"
make_vips install
for binary in "$BUILD_DIR"/bin/*; do
    case "$binary" in *-pthreads|*-openmp) continue ;; esac
    mv "$binary" "$binary-$VERSION"
done
test -x "$BUILD_DIR/bin/vips-$VERSION"
