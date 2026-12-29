#!/bin/sh
# Installs Lua 5.0, the version the 1.12 client uses, on Ubuntu 24.04 (amd64).
# Current Ubuntu releases no longer package it, so the last official packages are used.
set -eu
url=http://old-releases.ubuntu.com/ubuntu/pool/universe/l/lua50
dir=$(mktemp -d)
cd "$dir"
chmod 755 "$dir"
for p in lua50 liblua50 liblualib50; do
  curl -fsSL --retry 5 --retry-all-errors -O "$url/${p}_5.0.3-8.1_amd64.deb"
done
sha256sum -c - <<'SUMS'
ec332e9f02073d725a5f68663dc52b0d7e93e3ec5c3f6dc111fd879bbf140f29  lua50_5.0.3-8.1_amd64.deb
a8cb37503f32cfb733e048626cb8742de257d5a1fc5224beb0ed7c53cc265226  liblua50_5.0.3-8.1_amd64.deb
0eba086d23b4ad5a8b151689ef6fbc3a01d38fb34f4999316ddcb7d6310d8a6c  liblualib50_5.0.3-8.1_amd64.deb
SUMS
sudo apt-get update
sudo apt-get install -y ./*.deb
