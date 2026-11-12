#!/bin/sh
set -eu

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

# Specify Input
case $INPUT in
    "test") ARGS="${RUN_DIR}/sequenceB_1 4 1 100 3 0" ;;
    "simdev") ARGS="${RUN_DIR}/sequenceB_1 4 1 100 3 0" ;;
    "simsmall") ARGS="${RUN_DIR}/sequenceB_1 4 1 1000 5 0" ;;
    "simmedium") ARGS="${RUN_DIR}/sequenceB_2 4 2 2000 5 0" ;;
    "simlarge") ARGS="${RUN_DIR}/sequenceB_4 4 4 4000 5 0" ;;
    *) echo "Invalid input size specified!"; exit 1 ;;
esac

${RUNNER:-} $(pwd)/build/${PLATFORM}/${USAGE}/bin/bodytrack-${VERSION} $ARGS ${THREADS}
