#!/bin/sh
# SPDX-License-Identifier: EPL-2.0 OR Apache-2.0
set -eu
cd "$(dirname "$0")/.."
version=1.10.2
target=${TARGET:-x86_64-unknown-linux-gnu}
case "$target" in
  x86_64-unknown-linux-gnu|aarch64-unknown-linux-gnu) ;;
  *) echo "Unsupported target: $target" >&2; exit 1 ;;
esac
if [ "${1:-}" = "--existing" ]; then
  binary_dir=${BINARY_DIR:-target/release}
elif [ "$#" -eq 0 ]; then
  cargo build --locked --release --target "$target" -p zenoh-bridge-ros1
  binary_dir="target/$target/release"
else
  echo "Usage: sh scripts/package.sh [--existing]" >&2; exit 1
fi
name="zenoh-bridge-ros1-$version-$target"
mkdir -p dist
stage=$(mktemp -d "$PWD/dist/.package.XXXXXX")
trap 'rm -rf "$stage"' EXIT HUP INT TERM
mkdir -p "$stage/$name/licenses/rosrust"
cp "$binary_dir/zenoh-bridge-ros1" "$stage/$name/"
cp LICENSE NOTICE.md FORK.md CHANGELOG.md DEFAULT_CONFIG.json5 "$stage/$name/"
cp rosrust/LICENSE "$stage/$name/licenses/rosrust/LICENSE"
{
  echo "Unofficial community build; not an Eclipse Foundation release."
  echo "Version: $version"
  echo "Target: $target"
  echo "Source commit: $(git rev-parse HEAD 2>/dev/null || echo uncommitted-snapshot)"
  echo "Packaging mode: ${1:-locked-source-build}"
  echo "ROS1 end-to-end tests: not yet completed."
  echo "Native glibc binary: verify runtime compatibility before deployment."
} > "$stage/$name/BUILD-INFO.txt"
tar -czf "dist/$name.tar.gz" -C "$stage" "$name"
(cd dist && sha256sum "$name.tar.gz" > "$name.tar.gz.sha256")
echo "Created dist/$name.tar.gz and checksum"
