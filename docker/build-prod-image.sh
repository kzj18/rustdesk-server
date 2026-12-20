#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
cd "$repo_root"

revision="$(git rev-parse --short=12 HEAD)"
image_tag="${IMAGE_TAG:-rustdesk-server:1.1.16-jwt-${revision}}"
tmp_root="$(mktemp -d "${TMPDIR:-/tmp}/rustdesk-server-image.XXXXXX")"
trap 'rm -rf "$tmp_root"' EXIT

if [[ "$(id -u)" == "0" ]]; then
  echo "Run this build as the repository owner, not root." >&2
  exit 1
fi

src_dir="$tmp_root/src"
mkdir -p "$src_dir"
tar --exclude=./target --exclude=./.env --exclude=./db_v2.sqlite3 -cf - . |
  tar -C "$src_dir" -xf -
db_dir="$tmp_root/db"
mkdir -p "$db_dir"
cp db_v2.sqlite3 "$db_dir/build.sqlite3"

cache_root="${XDG_CACHE_HOME:-$HOME/.cache}/rustdesk-server-build"
mkdir -p "$cache_root/target"

docker build -f docker/builder.Dockerfile -t rustdesk-server-builder:1.90 docker
docker run --rm \
  --user "$(id -u):$(id -g)" \
  -e CARGO_HOME=/cargo \
  -e CARGO_TARGET_DIR=/target \
  -e HOME=/tmp \
  -e RUSTUP_HOME=/usr/local/rustup \
  -e CARGO_NET_GIT_FETCH_WITH_CLI=true \
  -e DATABASE_URL=sqlite:///db/build.sqlite3 \
  -v "${CARGO_HOME:-$HOME/.cargo}:/cargo" \
  -v "$src_dir:/src" \
  -v "$db_dir:/db" \
  -v "$cache_root/target:/target" \
  -w /src \
  rustdesk-server-builder:1.90 \
  cargo build --release --locked --bin hbbs --bin hbbr --bin rustdesk-utils

build_dir="$tmp_root/context"
mkdir -p "$build_dir"

cp -a docker/. "$build_dir/"
install -m 0755 \
  "$cache_root/target/release/hbbs" \
  "$cache_root/target/release/hbbr" \
  "$cache_root/target/release/rustdesk-utils" \
  "$build_dir/rootfs/usr/bin/"

docker build \
  --platform linux/amd64 \
  -f "$build_dir/Dockerfile" \
  -t "$image_tag" \
  "$build_dir"

docker image inspect "$image_tag" \
  --format 'image={{.Id}} digests={{json .RepoDigests}}'
printf 'Built image: %s\n' "$image_tag"
