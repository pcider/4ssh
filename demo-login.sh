#!/usr/bin/env bash
# Prove the d=4 key logs into a real sshd. Throwaway, loopback:2222, no root,
# never touches your ~/.ssh or system sshd config.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
port=2222
[ -x "$here/out/4ssh" ] || { echo "build first: ./build.sh"; exit 1; }

"$here/out/ssh-keygen" -q -t ed25519 -f "$here/hostkey" -N "" -C test-host <<<y >/dev/null 2>&1 || \
  "$here/out/ssh-keygen" -q -t ed25519 -f "$here/hostkey" -N "" -C test-host
cat > "$here/sshd_test.conf" <<CONF
Port $port
ListenAddress 127.0.0.1
HostKey $here/hostkey
PidFile $here/sshd.pid
AuthorizedKeysFile $here/emudhra4_ecdsa.pub
PubkeyAuthentication yes
PasswordAuthentication no
UsePAM no
StrictModes no
PubkeyAcceptedAlgorithms +ecdsa-sha2-nistp384
CONF

/usr/sbin/sshd -D -e -f "$here/sshd_test.conf" -p $port & SSHD=$!
trap 'kill $SSHD 2>/dev/null' EXIT
sleep 2
"$here/out/4ssh" -i "$here/emudhra4_ecdsa" -p $port \
  -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
  -o IdentitiesOnly=yes -o PubkeyAcceptedAlgorithms=+ecdsa-sha2-nistp384 \
  "$(id -un)@127.0.0.1" 'echo "LOGGED IN as $(id -un) on $(hostname) via d=4 key"; id'
