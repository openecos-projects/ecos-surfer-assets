#!/usr/bin/env bash
# Stage the kepler-formal release layout from a CMake build tree.
#
# Usage: package-kepler-formal.sh <build-dir> <version> <pin> <out-dir>
#
# Produces <out-dir>/kepler-formal-<version>-linux-x86_64.tar.gz{,.sha256}.
# The layout matches the upstream release format so the ECC CLI's
# CHIPCOMPILER_KEPLER_FORMAL_ROOT resolution (root wrapper, then
# bin/kepler-formal, then PATH) works unchanged.
#
# Run from a keplertech/kepler-formal checkout: the runtime-dependency
# collection reuses the upstream tools/bundle_linux_runtime_dependencies.sh.
set -euo pipefail

if [[ $# -ne 4 ]]; then
  echo "Usage: $0 <build-dir> <version> <pin> <out-dir>" >&2
  exit 2
fi

build_dir="$(readlink -f "$1")"
version="$2"
pin="$3"
out_dir="$4"

bin_src="$build_dir/src/bin/kepler-formal"
[[ -x "$bin_src" ]] || { echo "error: missing $bin_src" >&2; exit 1; }
[[ -f "$build_dir/src/bin/naja.so" ]] || { echo "error: missing naja.so" >&2; exit 1; }

stage="kepler-formal-${version}-linux-x86_64"
rm -rf "$stage"
mkdir -p "$stage/bin"

# Binaries plus the dlopen'ed naja module next to the executable.
cp "$bin_src" "$stage/bin/kepler-formal"
cp "$build_dir/src/bin/naja.so" "$stage/bin/naja.so"

# Recursively collect non-host shared libraries into lib/.
bash tools/bundle_linux_runtime_dependencies.sh "$PWD/$stage"

# Self-contained loading without the wrapper: $ORIGIN relative rpaths.
patchelf --set-rpath '$ORIGIN/../lib' "$stage/bin/kepler-formal" "$stage/bin/naja.so"
for so in "$stage"/lib/*.so*; do
  patchelf --set-rpath '$ORIGIN' "$so"
done

# Root wrapper: the preferred entry point for the ECC CLI.
cat > "$stage/kepler-formal" <<'EOF'
#!/bin/sh
# kepler-formal launcher: prefer the libraries bundled in this distribution.
DIR="$(cd "$(dirname "$0")" && pwd)"
export LD_LIBRARY_PATH="${DIR}/lib${LD_LIBRARY_PATH:+:${LD_LIBRARY_PATH}}"
exec "${DIR}/bin/kepler-formal" "$@"
EOF
chmod 0755 "$stage/kepler-formal"

# License compliance: GPL-3.0-only redistribution keeps the license text.
cp LICENSE.rst "$stage/LICENSE.rst"
cat > "$stage/README.md" <<EOF
# kepler-formal ${version}

Equivalence checking engine for the ECOS Studio lec/postRouteLec flow steps.
Built from https://github.com/keplertech/kepler-formal@${pin}.
License: GPL-3.0-only (LICENSE.rst); invoked by ECOS Studio as a separate
process.
EOF

mkdir -p "$out_dir"
archive="${stage}.tar.gz"
tar --sort=name --mtime='@0' --numeric-owner --owner=0 --group=0 \
  -czf "$out_dir/$archive" "$stage"
(
  cd "$out_dir"
  sha256sum "$archive" > "${archive}.sha256"
)

echo "packaged $out_dir/$archive"
