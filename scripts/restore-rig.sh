#!/usr/bin/env bash
set -euo pipefail
cd "${PIXI_PROJECT_ROOT:?Run through pixi run --as-is restore}"

unset LD_LIBRARY_PATH
# Keep the project CLI independent of the system rig version.
rig="$PIXI_PROJECT_ROOT/.pixi/rig/bin/rig"
if [[ ! -x "$rig" ]] || [[ "$("$rig" --version)" != *" 0.12.1" ]]; then
  staging="$(mktemp -d .pixi/rig-install.XXXXXXXX)"
  trap 'rm -rf "$staging"' EXIT
  curl -fsSL --retry 3 -o "$staging/rig.tar.gz" \
    https://github.com/r-lib/rig/releases/download/v0.12.1/rig-linux-x86_64-0.12.1.tar.gz
  echo "690c8554dbc41c64f7eb9690df9a7cc9280f6e074327e2832ad3961ff18a2c5d  $staging/rig.tar.gz" | sha256sum -c -
  tar -xzf "$staging/rig.tar.gz" -C "$staging" bin/rig
  mkdir -p "$(dirname "$rig")"
  mv "$staging/bin/rig" "$rig"
fi

"$rig" proj lock --check
r_version="$(python -c 'import tomllib; print(tomllib.load(open("rproj.lock", "rb"))["targets"][0]["r_version"])')"
"$rig" add "$r_version" --no-default --without-path --without-pak --without-fonts
# Use the host toolchain for portable R. CmdStan uses the Pixi toolchain.
sync_packages() {
  PATH="/usr/bin:/bin:$PATH" R_MAKEVARS_USER="$PIXI_PROJECT_ROOT/scripts/Makevars" \
    "$rig" proj sync --locked --no-install-r --no-sysreqs --max-concurrent 1 "$@"
}
# rmsb needs rstantools at configure time but only lists it in Suggests.
if [[ ! -f .rvenv/lib/rstantools/DESCRIPTION ]]; then
  sync_packages --no-dev --inexact
fi
sync_packages
.rvenv/bin/Rscript scripts/register-kernel.R
