#!/usr/bin/env bash
# Build a patched OpenSSH (ssh -> 4ssh, plus ssh-keygen) that will load
# ECDSA keys with tiny private scalars (e.g. the eMudhra d=4 key).
# Runs the compile inside ubuntu:22.04 so no -dev packages touch the host.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
out="$here/out"; mkdir -p "$out"

cat > "$here/.build-inner.sh" <<'INNER'
set -e
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq git gcc make autoconf automake libssl-dev zlib1g-dev libc6-dev python3-minimal >/dev/null
cd /tmp
git clone --depth 1 https://github.com/openssh/openssh-portable.git src
python3 /work/apply-patch.py /tmp/src/sshkey.c
cd /tmp/src
autoreconf -i
./configure
make -j"$(nproc)" ssh ssh-keygen
cp ssh /out/4ssh
cp ssh-keygen /out/ssh-keygen
chown -R "$HOSTUID:$HOSTGID" /out
echo "BUILD OK -> out/4ssh out/ssh-keygen"
INNER

docker run --rm \
  -e HOSTUID="$(id -u)" -e HOSTGID="$(id -g)" \
  -v "$here:/work:ro" \
  -v "$out:/out" \
  ubuntu:22.04 bash /work/.build-inner.sh
rm -f "$here/.build-inner.sh"
