#!/bin/sh
set -eu
cd -- "$(dirname -- "$0")"
archive=parsec-rv-libs.tar.gz
digest=7347b1060e68f6537fc9cb75cfb1b39fc2af5e3979ae661d4d0f4454d1607be9
if ! printf '%s  %s\n' "$digest" "$archive" | sha256sum -c --status 2>/dev/null; then
    echo "Downloading $archive (release v0.0.1)..."
    curl -fL --retry 3 --connect-timeout 15 -C - \
        -H 'Accept: application/octet-stream' \
        'https://api.github.com/repos/ChrisYzcc/parsec-riscv/releases/assets/323759901?download=1' \
        -o "$archive.part"
    printf '%s  %s\n' "$digest" "$archive.part" | sha256sum -c -
    mv "$archive.part" "$archive"
fi
tar -xzf "$archive"
echo "Installed $archive"
