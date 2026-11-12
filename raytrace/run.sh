#!/bin/sh
set -eu

BENCH_DIR="$(pwd)"
RUN_DIR="$(pwd)/build/${PLATFORM}/run"

if [ ! -d "${RUN_DIR}" ]; then
    mkdir -p ${RUN_DIR}
else
    rm -rf ${RUN_DIR}/*
fi

# Unzip input file
echo "Unzipping input file..."
INPUT_ARCHIVE="inputs/input_${INPUT}.tar.gz"
[ -f "$INPUT_ARCHIVE" ] || INPUT_ARCHIVE="inputs/input_${INPUT}.tar"
tar -xf "$INPUT_ARCHIVE" -C "$RUN_DIR"
echo "Unzipping completed."
echo

case $INPUT in
    "test") ARGS="octahedron.obj -automove -nthreads ${THREADS} -frames 1 -res 1 1";;
    "simdev") ARGS="bunny.obj -automove -nthreads ${THREADS} -frames 1 -res 16 16";;
    "simsmall") ARGS="happy_buddha.obj -automove -nthreads ${THREADS} -frames 3 -res 480 270";;
    "simmedium") ARGS="happy_buddha.obj -automove -nthreads ${THREADS} -frames 3 -res 960 540";;
    "simlarge") ARGS="happy_buddha.obj -automove -nthreads ${THREADS} -frames 3 -res 1920 1080";;
    *) echo "Invalid input size specified!"; exit 1 ;;
esac

# Run raytrace
cd ${RUN_DIR}
${RUNNER:-} ${BENCH_DIR}/build/${PLATFORM}/${USAGE}/bin/rtview-${VERSION} ${ARGS}
cd ${BENCH_DIR}
