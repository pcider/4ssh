#!/usr/bin/env python3
"""Generate a NIST P-384 ECDSA SSH key whose private scalar is exactly d=4.
Mirrors eMudhra's "EM OV TLS CA - G3C" intermediate (Oct 2026 incident).
Requires: cryptography.  Run: uv run --with cryptography python -I make-d4-key.py
"""
from cryptography.hazmat.primitives.asymmetric import ec
from cryptography.hazmat.primitives import serialization as s

D = 4
k = ec.derive_private_key(D, ec.SECP384R1())
open("emudhra4_ecdsa", "wb").write(
    k.private_bytes(s.Encoding.PEM, s.PrivateFormat.OpenSSH, s.NoEncryption()))
open("emudhra4_ecdsa.pub", "wb").write(
    k.public_key().public_bytes(s.Encoding.OpenSSH, s.PublicFormat.OpenSSH)
    + b" emudhra-d4-demo\n")
n = k.public_key().public_numbers()
print("d =", D)
print("Qx =", hex(n.x))
print("Qy =", hex(n.y))
