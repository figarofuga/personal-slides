#!/usr/bin/env bash
set -euo pipefail
cd "${PIXI_PROJECT_ROOT:?Run through pixi run --as-is check}"
.pixi/rig/bin/rig proj lock --check
.pixi/rig/bin/rig proj sync --frozen --check
versions="$(mktemp)"
trap 'rm -f "$versions"' EXIT
python - <<'PY' > "$versions"
import tomllib

with open("rproj.lock", "rb") as lock:
    target, = tomllib.load(lock)["targets"]
print("r_version", "package", "version", sep="\t")
for package in target["packages"]:
    print(target["r_version"], package["package"], package["version"], sep="\t")
PY
.rvenv/bin/Rscript scripts/check-environment.R "$versions"
