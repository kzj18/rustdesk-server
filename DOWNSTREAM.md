# Downstream maintenance notes

This fork tracks `lejianwen/rustdesk-server` (`forapi`) and is maintained for
the production RustDesk deployment.

## Current delta

- Upstream server base: `rustdesk/rustdesk-server` tag `1.1.16`.
- Preserves the downstream `MUST_LOGIN` / `RUSTDESK_API_JWT_KEY` enforcement and
  websocket support.
- Removes command-line printing of the JWT secret and adds focused JWT tests.
- Fails closed when `MUST_LOGIN=Y` but `RUSTDESK_API_JWT_KEY` is empty.
- Retains upstream `1.1.16` security fixes, including disabling the
  unauthenticated UDP punch-hole request path and correcting the stale-peer
  timeout overflow.

## Build

The production image is built from the checked-out commit:

```bash
bash docker/build-prod-image.sh
```

The script compiles `hbbs`, `hbbr`, and `rustdesk-utils` with `--locked`, then
builds the amd64 s6 image from `lejianwen/rustdesk-api:v2.7` pinned by digest.
The s6-overlay archives are pinned and checksum-verified in `docker/Dockerfile`.

## Updating from upstream

```bash
git fetch upstream --tags
git checkout prod/1.1.16-jwt
git merge <upstream-tag>
```

Resolve conflicts in `src/rendezvous_server.rs` without dropping the
`MUST_LOGIN`/JWT checks. Run `cargo test --workspace --locked` and rebuild the
image before deployment.
