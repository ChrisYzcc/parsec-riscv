#!/bin/sh
set -eu
PARSECDIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
ALL="blackscholes bodytrack canneal dedup facesim ferret fluidanimate freqmine streamcluster swaptions x264 vips"
INPUTS=test
USAGE=normal
while getopts "i:u:h" opt; do
    case "$opt" in
        i) INPUTS=$OPTARG ;;
        u) USAGE=$OPTARG ;;
        h) echo "Usage: $0 [-i 'test simdev simsmall simmedium simlarge'] [-u normal|profiling|checkpoint]"; exit 0 ;;
        *) exit 2 ;;
    esac
done
shift $((OPTIND - 1))
[ "$#" -eq 0 ] || { echo "Unexpected argument: $1" >&2; exit 2; }
case "$USAGE" in normal|profiling|checkpoint) ;; *) echo "Unknown usage: $USAGE" >&2; exit 2 ;; esac
[ -n "$INPUTS" ] || { echo "At least one input set is required" >&2; exit 2; }
for input in $INPUTS; do
    case "$input" in test|simdev|simsmall|simmedium|simlarge) ;; *) echo "Unknown input: $input" >&2; exit 2 ;; esac
done
# Validate everything before replacing a previous package.
for program in $ALL; do
    version=pthreads
    [ "$program" != freqmine ] || version=openmp
    [ -x "$PARSECDIR/$program/build/rv64/$USAGE/bin/$program-$version" ] || {
        echo "Missing RISC-V executable for $program; run ./build.sh -p all -r -u $USAGE" >&2; exit 1;
    }
    if [ -d "$PARSECDIR/$program/inputs" ]; then
        for input in $INPUTS; do
            for archive in "input_$input.tar.gz" "input_$input.tar"; do
                [ ! -f "$PARSECDIR/$program/inputs/$archive" ] || break
            done
            [ -f "$PARSECDIR/$program/inputs/$archive" ] || {
                echo "Missing $input inputs for $program; run ./install_inputs.sh" >&2; exit 1;
            }
        done
    fi
done
pack="$PARSECDIR/parsec_rv_pack"
staging=$(mktemp -d "$PARSECDIR/.parsec_rv_pack.XXXXXX")
trap 'rm -rf "$staging"' EXIT HUP INT TERM
for program in $ALL; do
    target="$staging/$program"
    mkdir -p "$target/build/rv64/$USAGE/bin"
    for version in pthreads openmp; do
        binary="$PARSECDIR/$program/build/rv64/$USAGE/bin/$program-$version"
        if [ -x "$binary" ]; then
            cp "$binary" "$target/build/rv64/$USAGE/bin/"
        fi
    done
    cp "$PARSECDIR/$program/run.sh" "$target/"
    if [ -d "$PARSECDIR/$program/inputs" ]; then
        mkdir -p "$target/inputs"
        for input in $INPUTS; do
            archive="input_$input.tar.gz"
            [ -f "$PARSECDIR/$program/inputs/$archive" ] || archive="input_$input.tar"
            cp -L "$PARSECDIR/$program/inputs/$archive" "$target/inputs/"
        done
    fi
done
cp "$PARSECDIR/run.sh" "$staging/"
rm -rf "$pack"
mv "$staging" "$pack"
echo "Package ready: $pack"
