#!/usr/bin/env bash
# Modified from upstream by Bluetwinklez (renamed for Lantern); see NOTICE.
# Validate the staged Arch launcher without building or opening Lantern Vector.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
stage="$work/source"
dst="$work/dist"
base=lantern-vector-0.0.1-nightly.1-linux-x86_64
mkdir -p "$stage/bin" "$dst" "$work/extract"

# A local argv/env recorder stands in for the compiled binaries. It never opens a UI. The shape is
# the one package.sh stages for the handoff: the GUI as `bin/lantern-vector-bin` and the launcher as
# `bin/lantern-vector`.
cat >"$stage/bin/lantern-vector-bin" <<'RECORDER'
#!/bin/sh
printf 'CONFIG=<%s>\n' "${LANTERN_VECTOR_CONFIG_DIR:-}"
for arg in "$@"; do
  printf '<%s>\n' "$arg"
done
RECORDER
chmod 755 "$stage/bin/lantern-vector-bin"
cp "$stage/bin/lantern-vector-bin" "$stage/bin/lantern-vector-cli"
cp "$HERE/nightly-launch.sh" "$stage/bin/lantern-vector"
chmod 755 "$stage/bin/lantern-vector"

bash "$HERE/nightly-arch-tar.sh" "$stage" "$work/stage" "$dst" "$base"
tar -xzf "$dst/$base.tar.gz" -C "$work/extract"
bin="$work/extract/$base/bin"
# The standard Nightly layout: `bin/lantern-vector` is the launcher and `bin/.lantern-vector-nightly/
# lantern-vector-bin` the GUI it starts.
cmp "$HERE/nightly-launch.sh" "$bin/lantern-vector"
cmp "$stage/bin/lantern-vector-bin" "$bin/.lantern-vector-nightly/lantern-vector-bin"
[[ ! -e "$bin/lantern-vector-bin" ]]
# Simulate the existing Arch bin-tree copy and public launcher rename.
mkdir -p "$work/installed"
cp -R "$bin" "$work/installed/bin"
bin="$work/installed/bin"
mv "$bin/lantern-vector" "$bin/lantern-vector-nightly"
mv "$bin/lantern-vector-cli" "$bin/lantern-vector-nightly-cli"

[[ ! -e "$stage/bin/.lantern-vector-nightly" ]]
cmp "$HERE/nightly-launch.sh" "$bin/lantern-vector-nightly"
cmp "$stage/bin/lantern-vector-bin" "$bin/.lantern-vector-nightly/lantern-vector-bin"
cmp "$stage/bin/lantern-vector-cli" "$bin/lantern-vector-nightly-cli"
export HOME="$work/home with space"
unset XDG_DATA_HOME LANTERN_VECTOR_CONFIG_DIR
expect() {
  expected="$1"
  shift
  actual=$(PATH="$bin:$PATH" lantern-vector-nightly "$@")
  if [[ "$actual" != "$expected" ]]; then
    printf 'expected:\n%s\nactual:\n%s\n' "$expected" "$actual" >&2
    exit 1
  fi
}
# The launcher hands the GUI its channel's profile (the Launcher's own protocol), and everything it
# was given becomes a file after `--`, even a name that looks like an option.
expect "$(printf 'CONFIG=<>\n<--launch-profile>\n<nightly-v1>\n<--profile-root>\n<%s>\n<-->\n' "$HOME/.local/share/lantern-vector-nightly")"
export XDG_DATA_HOME="$work/xdg with space"
expect "$(printf 'CONFIG=<>\n<--launch-profile>\n<nightly-v1>\n<--profile-root>\n<%s>\n<-->\n<%s>\n<%s>\n' \
  "$XDG_DATA_HOME/lantern-vector-nightly" 'drawing with spaces.svg' '--other-name.svg')" \
  'drawing with spaces.svg' '--other-name.svg'
# A version or help query reaches the GUI without a profile: it answers before any root exists.
expect "$(printf 'CONFIG=<>\n<--version>\n')" --version
expect "$(printf 'CONFIG=<>\n<-V>\n')" -V
expect "$(printf 'CONFIG=<>\n<--help>\n')" --help
# The Launcher's own invocation passes through untouched, and a caller-written delimiter is not doubled.
expect "$(printf 'CONFIG=<>\n<--launch-profile>\n<nightly-v1>\n<--profile-root>\n<%s>\n<--version>\n' "$work/launcher root")" \
  --launch-profile nightly-v1 --profile-root "$work/launcher root" --version
expect "$(printf 'CONFIG=<>\n<--launch-profile>\n<nightly-v1>\n<--profile-root>\n<%s>\n<-->\n<%s>\n' \
  "$XDG_DATA_HOME/lantern-vector-nightly" 'sample.svg')" -- sample.svg
# A LANTERN_VECTOR_CONFIG_DIR in the caller's environment is not turned into the profile: the launcher
# passes it through untouched, and the nightly build then refuses that variable.
unset XDG_DATA_HOME
LANTERN_VECTOR_CONFIG_DIR="$work/explicit with space" \
  expect "$(printf 'CONFIG=<%s>\n<--launch-profile>\n<nightly-v1>\n<--profile-root>\n<%s>\n<-->\n<%s>\n' "$work/explicit with space" "$HOME/.local/share/lantern-vector-nightly" 'sample.svg')" sample.svg

echo "PASS: Arch Nightly handoff passes the nightly profile and preserves launch arguments"
