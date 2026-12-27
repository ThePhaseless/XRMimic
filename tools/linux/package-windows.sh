#!/bin/sh
# Cross-build the Windows runtime on Linux (x86_64-pc-windows-gnu) into a flat
# folder that works where it is copied, a Proton prefix's drive included:
#
#   tools/linux/package-windows.sh [folder]     default: target/package/XRMimic-windows-x64-gnu
#
# Needs Rust with that target, MinGW-w64 and Python 3. tools/linux/Containerfile has them:
#
#   podman build -t xrmimic-build tools/linux
#   podman run --rm --security-opt label=disable -v "$PWD:/src" -w /src xrmimic-build sh tools/linux/package-windows.sh
#
# The zip for users is tools/package.ps1's (built with MSVC, with the pages and the tests).
set -eu
cd "$(dirname "$0")/../.."
triple=x86_64-pc-windows-gnu
rel=${CARGO_TARGET_DIR:-target}/$triple/release
out=${1:-${CARGO_TARGET_DIR:-target}/package/XRMimic-windows-x64-gnu}
cargo build --release --locked --target $triple -p xrmimic-runtime -p xrmimic-select -p xrmimic-launch -p xrmimic-server
mkdir -p "$out"
cp "$rel/xrmimic_runtime.dll" "$rel/xrmimic-select.exe" "$rel/xrmimic-launch.exe" "$rel/xrmimic-server.exe" LICENSE-MIT LICENSE-APACHE "$out/"
sed 's|target/release/|./|' xrmimic.json > "$out/xrmimic.json"
python3 tools/notices.py $triple "$out/THIRD-PARTY-LICENSES.txt"
echo "$out"
