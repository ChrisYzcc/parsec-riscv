#!/bin/sh
set -eu
PARSECDIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
PLATFORM=native
PROGRAM=blackscholes
VERSION=pthreads
INPUT=test
THREADS=1
USAGE=normal
while getopts "p:rv:hi:n:u:" opt; do
    case "$opt" in
        p) PROGRAM=$OPTARG ;;
        r) PLATFORM=rv64 ;;
        v) VERSION=$OPTARG ;;
        i) INPUT=$OPTARG ;;
        n) THREADS=$OPTARG ;;
        u) USAGE=$OPTARG ;;
        h) echo "Usage: $0 [-p program] [-r] [-v pthreads|openmp] [-i input] [-n threads] [-u normal|profiling|checkpoint]"
           echo "Defaults: blackscholes, native, pthreads, test, 1 thread, normal."
           echo "Set RUNNER=qemu-riscv64 to run normal RISC-V binaries on a host."
           exit 0 ;;
        *) exit 2 ;;
    esac
done
shift $((OPTIND - 1))
[ "$#" -eq 0 ] || { echo "Unexpected argument: $1" >&2; exit 2; }
case "$PROGRAM" in
    blackscholes|bodytrack|canneal|dedup|facesim|ferret|fluidanimate|freqmine|raytrace|streamcluster|swaptions|vips|x264) ;;
    *) echo "Unknown program: $PROGRAM" >&2; exit 2 ;;
esac
case "$VERSION" in pthreads|openmp) ;; *) echo "Unknown version: $VERSION" >&2; exit 2 ;; esac
case "$INPUT" in test|simdev|simsmall|simmedium|simlarge) ;; *) echo "Unknown input: $INPUT" >&2; exit 2 ;; esac
case "$USAGE" in normal|profiling|checkpoint) ;; *) echo "Unknown usage: $USAGE" >&2; exit 2 ;; esac
case "$THREADS" in ''|*[!0-9]*|0) echo "Threads must be a positive integer" >&2; exit 2 ;; esac
case "$PROGRAM" in
    freqmine) VERSION=openmp ;;
    blackscholes|bodytrack|raytrace|vips|x264) ;;
    *) VERSION=pthreads ;;
esac
export PLATFORM PROGRAM VERSION INPUT THREADS USAGE
binary="$PARSECDIR/$PROGRAM/build/$PLATFORM/$USAGE/bin/$PROGRAM-$VERSION"
if [ "$PROGRAM" = raytrace ]; then
    binary="$PARSECDIR/$PROGRAM/build/$PLATFORM/$USAGE/bin/rtview-$VERSION"
fi
[ -x "$binary" ] || { echo "Executable not found: $binary" >&2; exit 1; }
echo "=== Running $PROGRAM ($PLATFORM, $VERSION, $USAGE; $INPUT; $THREADS threads) ==="
cd "$PARSECDIR/$PROGRAM"
sh ./run.sh
