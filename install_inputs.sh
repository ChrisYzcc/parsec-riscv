#!/bin/sh
set -eu
cd -- "$(dirname -- "$0")"
archive=parsec-sim-inputs.tar.gz
digest=e998b7090697564ac86a26791bc2927eb194e88acedbcf8044d8ad9484b75aff
if ! printf '%s  %s\n' "$digest" "$archive" | sha256sum -c --status 2>/dev/null; then
    echo "Downloading $archive (release v0.0.1)..."
    curl -fL --retry 3 --connect-timeout 15 -C - \
        -H 'Accept: application/octet-stream' \
        'https://api.github.com/repos/ChrisYzcc/parsec-riscv/releases/assets/323776718?download=1' \
        -o "$archive.part"
    printf '%s  %s\n' "$digest" "$archive.part" | sha256sum -c -
    mv "$archive.part" "$archive"
fi
tar -xzf "$archive" --strip-components=1
echo "Installed $archive"
