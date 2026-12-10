#!/usr/bin/env bash
# Modified from upstream by Bluetwinklez (renamed for Lantern); see NOTICE.
# Stage the Lantern Vector Nightly-only handoff for the Arch packager.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
source_tree="$1"
work="$2"
destination="$3"
basename="$4"
stage="$work/$basename"

mkdir -p "$work"
cp -R "$source_tree" "$stage"
mkdir "$stage/bin/.lantern-vector-nightly"
# The GUI goes into the hidden folder; `bin/lantern-vector` below is the launcher that starts it.
mv "$stage/bin/lantern-vector-bin" "$stage/bin/.lantern-vector-nightly/lantern-vector-bin"
cp "$here/nightly-launch.sh" "$stage/bin/lantern-vector"
chmod 755 "$stage/bin/lantern-vector"
tar -C "$work" -czf "$destination/$basename.tar.gz" "$basename"
echo "wrote $destination/$basename.tar.gz"
