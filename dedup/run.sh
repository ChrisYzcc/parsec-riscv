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

case $INPUT in
    "test") ARGS="-c -p -v -i test.dat -o output.dat.ddp";;
    "simdev") ARGS="-c -p -v -i hamlet.dat -o output.dat.ddp";;
    "simsmall") ARGS="-c -p -v -i media.dat -o output.dat.ddp";;
    "simmedium") ARGS="-c -p -v -i media.dat -o output.dat.ddp";;
    "simlarge") ARGS="-c -p -v -i media.dat -o output.dat.ddp";;
    *) echo "Invalid input size specified!"; exit 1 ;;
esac

# Run dedup
cd ${RUN_DIR}
${RUNNER:-} ${BENCH_DIR}/build/${PLATFORM}/${USAGE}/bin/dedup-${VERSION} ${ARGS} -t ${THREADS}
cd ${BENCH_DIR}
