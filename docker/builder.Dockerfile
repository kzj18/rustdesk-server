FROM rust:1.90-alpine

RUN apk add --no-cache \
  bash \
  build-base \
  ca-certificates \
  clang \
  clang-dev \
  cmake \
  git \
  libsodium-dev \
  llvm-dev \
  perl \
  pkgconf \
  protobuf \
  protobuf-dev \
  sqlite-dev
