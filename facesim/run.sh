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

# Run facesim
cd ${RUN_DIR}
${RUNNER:-} ${BENCH_DIR}/build/${PLATFORM}/${USAGE}/bin/facesim-${VERSION} -timing -threads ${THREADS}
cd ${BENCH_DIR}
