#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
cd "$repo_root"

revision="$(git rev-parse --short=12 HEAD)"
image_tag="${IMAGE_TAG:-rustdesk-server:1.1.16-jwt-${revision}}"
tmp_root="$(mktemp -d "${TMPDIR:-/tmp}/rustdesk-server-image.XXXXXX")"
trap 'rm -rf "$tmp_root"' EXIT

cp db_v2.sqlite3 "$tmp_root/build.sqlite3"
DATABASE_URL="sqlite://$tmp_root/build.sqlite3" \
  cargo build --release --locked --bin hbbs --bin hbbr --bin rustdesk-utils

build_dir="$tmp_root/context"
mkdir -p "$build_dir"

cp -a docker/. "$build_dir/"
install -m 0755 \
  target/release/hbbs \
  target/release/hbbr \
  target/release/rustdesk-utils \
  "$build_dir/rootfs/usr/bin/"

docker build \
  --platform linux/amd64 \
  -f "$build_dir/Dockerfile" \
  -t "$image_tag" \
  "$build_dir"

docker image inspect "$image_tag" \
  --format 'image={{.Id}} digests={{json .RepoDigests}}'
printf 'Built image: %s\n' "$image_tag"
