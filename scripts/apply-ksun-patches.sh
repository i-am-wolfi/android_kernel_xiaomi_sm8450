#!/bin/sh
# Apply the local KernelSU-Next patches required by this kernel tree.
#
# The patches are kept in scripts/ksun-patches/ instead of a forked submodule
# so that the KernelSU-Next gitlink can stay on the upstream dev branch.
set -eu

ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
KSU_DIR="$ROOT/KernelSU-Next"
PATCH_DIR="$ROOT/scripts/ksun-patches"

if [ ! -d "$KSU_DIR/kernel" ]; then
    echo "KernelSU-Next is not initialized; run 'git submodule update --init --recursive'." >&2
    exit 1
fi

for patch in "$PATCH_DIR"/*.diff; do
    [ -f "$patch" ] || continue
    name="$(basename "$patch")"

    if git -C "$KSU_DIR" apply --check "$patch" >/dev/null 2>&1; then
        git -C "$KSU_DIR" apply "$patch"
        echo "Applied $name"
    elif git -C "$KSU_DIR" apply --reverse --check "$patch" >/dev/null 2>&1; then
        echo "Already applied: $name"
    else
        echo "Failed to apply $name to KernelSU-Next" >&2
        exit 1
    fi
done
