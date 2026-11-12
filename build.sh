#!/bin/sh
set -eu

PARSECDIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
export PARSECDIR
PLATFORM=native
PROGRAM=blackscholes
VERSION=pthreads
USAGE=normal
ALL="blackscholes bodytrack canneal dedup facesim ferret fluidanimate freqmine streamcluster swaptions x264 vips"

while getopts "p:ru:hv:j:" opt; do
    case "$opt" in
        p) PROGRAM=$OPTARG ;;
        r) PLATFORM=rv64 ;;
        u) USAGE=$OPTARG ;;
        v) VERSION=$OPTARG ;;
        j) JOBS=$OPTARG ;;
        h) echo "Usage: $0 [-p program|all] [-r] [-v pthreads|openmp] [-u normal|profiling|checkpoint] [-j jobs]"
           echo "Defaults: blackscholes, native, pthreads, normal; JOBS=8."
           exit 0 ;;
        *) exit 2 ;;
    esac
done
shift $((OPTIND - 1))
[ "$#" -eq 0 ] || { echo "Unexpected argument: $1" >&2; exit 2; }
case "$PROGRAM" in
    all) PROGRAMS=$ALL ;;
    *) case " $ALL raytrace " in
           *" $PROGRAM "*) PROGRAMS=$PROGRAM ;;
           *) echo "Unknown program: $PROGRAM" >&2; exit 2 ;;
       esac ;;
esac
case "$VERSION" in pthreads|openmp) ;; *) echo "Unknown version: $VERSION" >&2; exit 2 ;; esac
case "$USAGE" in normal|profiling|checkpoint) ;; *) echo "Unknown usage: $USAGE" >&2; exit 2 ;; esac
JOBS=${JOBS:-8}
case "$JOBS" in ''|*[!0-9]*|0) echo "JOBS must be a positive integer" >&2; exit 2 ;; esac
export PLATFORM VERSION USAGE JOBS

if [ "$PLATFORM" = rv64 ]; then
    CROSS_COMPILE_PREFIX=${CROSS_COMPILE_PREFIX:-riscv64-linux-gnu-}
else
    CROSS_COMPILE_PREFIX=${CROSS_COMPILE_PREFIX:-}
fi
export CC="${CC:-${CROSS_COMPILE_PREFIX}gcc}"
export CXX="${CXX:-${CROSS_COMPILE_PREFIX}g++}"
export CPP="${CPP:-${CROSS_COMPILE_PREFIX}cpp}"
export LD="${LD:-${CROSS_COMPILE_PREFIX}ld}"
export NM="${NM:-${CROSS_COMPILE_PREFIX}nm}"
export STRIP="${STRIP:-${CROSS_COMPILE_PREFIX}strip}"
export AR="${AR:-${CROSS_COMPILE_PREFIX}ar}"
export RANLIB="${RANLIB:-${CROSS_COMPILE_PREFIX}ranlib}"
export M4="${M4:-m4}" MAKE="${MAKE:-make}"
for tool in "$CC" "$CXX" "$AR" "$RANLIB" "$MAKE"; do
    command -v "$tool" >/dev/null || { echo "Required tool not found: $tool" >&2; exit 1; }
done

export CFLAGS="${CFLAGS:--O3 -g -funroll-loops} ${PORTABILITY_FLAGS:-}"
export CXXFLAGS="${CXXFLAGS:--O3 -g -funroll-loops -fpermissive -fno-exceptions -std=c++98} ${PORTABILITY_FLAGS:-}"
export CPPFLAGS="${CPPFLAGS:-}" CXXCPPFLAGS="${CXXCPPFLAGS:-}"
export LDFLAGS="${LDFLAGS:-} -no-pie" LIBS="${LIBS:-}" EXTRA_LIBS="${EXTRA_LIBS:-}"
export USE_STATIC=${USE_STATIC:-yes}
case "$USE_STATIC" in
    yes) CFLAGS="$CFLAGS -static"; CXXFLAGS="$CXXFLAGS -static"; LDFLAGS="$LDFLAGS -static" ;;
    no) ;;
    *) echo "USE_STATIC must be yes or no" >&2; exit 2 ;;
esac

RV_LIB_PREFIX=${RV_LIB_PREFIX:-$PARSECDIR/parsec_rv_libs}
export OPENSSL_RV_DIR="$RV_LIB_PREFIX/riscv64-openssl"
export ZLIB_RV_DIR="$RV_LIB_PREFIX/riscv64-zlib"
export GSL_RV_DIR="$RV_LIB_PREFIX/riscv64-gsl"
export LIBJPEG_RV_DIR="$RV_LIB_PREFIX/riscv64-libjpeg"
export GLIB_RV_DIR="$RV_LIB_PREFIX/riscv64-glib"
export LIBXML2_RV_DIR="$RV_LIB_PREFIX/riscv64-libxml2"
export LIBFFI_RV_DIR="$RV_LIB_PREFIX/riscv64-libffi"
export PCRE2_RV_DIR="$RV_LIB_PREFIX/riscv64-pcre2"
if [ "$PLATFORM" = rv64 ]; then
    for lib in "$OPENSSL_RV_DIR" "$ZLIB_RV_DIR" "$GSL_RV_DIR" "$LIBJPEG_RV_DIR" \
               "$GLIB_RV_DIR" "$LIBXML2_RV_DIR" "$LIBFFI_RV_DIR" "$PCRE2_RV_DIR"; do
        CFLAGS="$CFLAGS -I$lib/include"
        CXXFLAGS="$CXXFLAGS -I$lib/include"
        LDFLAGS="$LDFLAGS -L$lib/lib"
    done
fi

if [ "$USAGE" != normal ]; then
    if [ "$USAGE" = profiling ]; then
        CFLAGS="$CFLAGS -DENABLE_PROFILING"
        CXXFLAGS="$CXXFLAGS -DENABLE_PROFILING"
    fi
    if [ "$PLATFORM" = rv64 ]; then
        CFLAGS="$CFLAGS -DNEMU"
        CXXFLAGS="$CXXFLAGS -DNEMU"
    fi
    hook_dir="$PARSECDIR/parsec_hooks/build/$PLATFORM/$USAGE"
    mkdir -p "$hook_dir/obj"
    cp -R "$PARSECDIR/parsec_hooks/src/." "$hook_dir/obj/"
    "$MAKE" -C "$hook_dir/obj" clean
    "$MAKE" -C "$hook_dir/obj" -j"$JOBS"
    "$MAKE" -C "$hook_dir/obj" install
    CFLAGS="$CFLAGS -I$hook_dir/include -DENABLE_PARSEC_HOOKS"
    CXXFLAGS="$CXXFLAGS -I$hook_dir/include -DENABLE_PARSEC_HOOKS"
    LDFLAGS="$LDFLAGS -L$hook_dir/lib"
    LIBS="$LIBS -lhooks"
fi

failed=""
for program in $PROGRAMS; do
    echo "=== Building $program ($PLATFORM, $VERSION, $USAGE) ==="
    # A separate shell preserves errexit inside each benchmark build script.
    if (cd "$PARSECDIR/$program" && sh ./build.sh); then
        echo "[OK] $program"
    else
        echo "[ERROR] Build failed: $program" >&2
        failed="$failed $program"
    fi
done
if [ -n "$failed" ]; then
    echo "Failed programs:$failed" >&2
    exit 1
fi
