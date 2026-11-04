# 4ssh

Log into SSH with eMudhra's d=4 key.

In October 2026 one of eMudhra's CA keys (`EM OV TLS CA - G3C`) turned out to have
a P-384 private key of just `d = 4`. This repo turns it into an SSH key and patches
OpenSSH so it will load it.

The key is public and authenticates nothing. Never put it in a real `authorized_keys`.

## Why the patch

Stock OpenSSH rejects ECDSA private keys that are too small, with
`invalid elliptic curve value`. `apply-patch.py` removes that check.

## Use

Needs Docker.

```bash
./build.sh        # builds out/4ssh
./demo-login.sh   # logs into a throwaway sshd on 127.0.0.1:2222
```

To make the key yourself:

```bash
uv run --with cryptography python -I make-d4-key.py
```

## Files

- `make-d4-key.py`: makes the d=4 key
- `apply-patch.py`: removes OpenSSH's EC key check
- `build.sh`: patches and builds OpenSSH as `4ssh` in Docker
- `demo-login.sh`: throwaway sshd plus a d=4 login
- `emudhra4_ecdsa`, `emudhra4_ecdsa.pub`: the key

OpenSSH is BSD-licensed. No OpenSSH source is included here.
