#!/bin/sh
set -eu

BENCH_DIR="$(pwd)"
RUN_DIR=${BENCH_DIR}/build/${PLATFORM}/run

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
    "test") ARGS="5 100 10.nets 1";;
    "simdev") ARGS="100 300 100.nets 2";;
    "simsmall") ARGS="10000 2000 100000.nets 32";;
    "simmedium") ARGS="15000 2000 200000.nets 64";;
    "simlarge") ARGS="15000 2000 400000.nets 128";;
    *) echo "Invalid input size specified!"; exit 1 ;;
esac

# Run canneal
cd ${RUN_DIR}
${RUNNER:-} ${BENCH_DIR}/build/${PLATFORM}/${USAGE}/bin/canneal-${VERSION} ${THREADS} ${ARGS}
cd ${BENCH_DIR}
