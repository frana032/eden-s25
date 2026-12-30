#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Fills an Eden tree with the pinned sources that patches 0022-0024 build against, and the NPU library:
#   npu/fetch-sources.sh <eden source folder>
set -euo pipefail
EDEN=$(cd "$1" && pwd)
HERE=$(cd "$(dirname "$0")" && pwd)

# Droid Deck: DXVK's DXBC translator, its wrapper, and the app side of lsfg-hexagon with DXBC support
DD_REPO=https://gitlab.com/droiddeck/DroidDeck.git  # moved here from GitHub at the end of December 2026; same commits
DD_COMMIT=3fcbe6862b6cc5c2919ee2f3b1f91ecb697163bb
# lsfg-hexagon: the program that runs on the NPU. npu/libthorflow_skel.so is its build_dsp.sh with Ubuntu 24.04's
# clang-18 and lld-18, bit for bit the library that Droid Deck pins
#   https://github.com/daniel-h-0/lsfg-hexagon at 984b772a1bc525eb90775a46e47ee87dd926b3db
SKEL_SHA256=ad59bdfded60484eb8ea1eecf1bc043fa0bb38a4f1bbadf2fef9c8660cdda772

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
git init -q "$WORK/dd"
git -C "$WORK/dd" remote add origin "$DD_REPO"
git -C "$WORK/dd" sparse-checkout set --no-cone /app/src/main/cpp/thirdparty/dxbc/ /app/src/main/cpp/framegen/lsfg/ /LICENSE
git -C "$WORK/dd" fetch -q --depth 1 --filter=blob:none origin "$DD_COMMIT"
git -C "$WORK/dd" checkout -q FETCH_HEAD
[ "$(git -C "$WORK/dd" rev-parse HEAD)" = "$DD_COMMIT" ]

CPP="$WORK/dd/app/src/main/cpp"
OUT="$EDEN/externals/lsfg-npu/upstream"
mkdir -p "$OUT/wrapper" "$OUT/npu"
cp -r "$CPP/thirdparty/dxbc" "$OUT/dxbc"
cp "$CPP/framegen/lsfg/lsfg_dxbc.cpp" "$OUT/"
cp "$CPP/framegen/lsfg/lsfg_dxbc.h" "$OUT/wrapper/"
cp "$CPP/framegen/lsfg/lsfg_dxbc.h" "$OUT/"
cp "$CPP/framegen/lsfg/npu/"*.[ch] "$OUT/npu/"
cp "$WORK/dd/LICENSE" "$OUT/LICENSE.DroidDeck"

echo "$SKEL_SHA256  $HERE/libthorflow_skel.so" | sha256sum -c -
install -Dm644 "$HERE/libthorflow_skel.so" "$EDEN/src/android/app/src/main/assets/lsfg-npu/libthorflow_skel.so"
echo "sources in $OUT"
