#!/bin/sh
set -eu

BENCH_DIR="$(pwd)"
RUN_DIR=${BENCH_DIR}/build/${PLATFORM}/run

if [ ! -d "${RUN_DIR}" ]; then
    mkdir -p ${RUN_DIR}
else
    rm -rf ${RUN_DIR}/*
fi

if [ "${VERSION}" = "pthreads" ]; then
    echo "Pthread version of Freqmine is not supported. Auto-selecting OpenMP version."
    VERSION="openmp"
fi

# Unzip input file
echo "Unzipping input file..."
INPUT_ARCHIVE="inputs/input_${INPUT}.tar.gz"
[ -f "$INPUT_ARCHIVE" ] || INPUT_ARCHIVE="inputs/input_${INPUT}.tar"
tar -xf "$INPUT_ARCHIVE" -C "$RUN_DIR"
echo "Unzipping completed."
echo

case $INPUT in
    "test") ARGS="${RUN_DIR}/T10I4D100K_3.dat 1" ;;
    "simdev") ARGS="${RUN_DIR}/T10I4D100K_1k.dat 3" ;;
    "simsmall") ARGS="${RUN_DIR}/kosarak_250k.dat 220" ;;
    "simmedium") ARGS="${RUN_DIR}/kosarak_500k.dat 410" ;;
    "simlarge") ARGS="${RUN_DIR}/kosarak_990k.dat 790" ;;
    *) echo "Invalid input size specified!"; exit 1 ;;
esac

export OMP_NUM_THREADS=${THREADS}

# Run freqmine
${RUNNER:-} ${BENCH_DIR}/build/${PLATFORM}/${USAGE}/bin/freqmine-${VERSION} ${ARGS}
