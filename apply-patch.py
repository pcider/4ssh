#!/usr/bin/env python3
"""Disable OpenSSH's EC weak-private-value bounds check in sshkey.c.
Removes the two rejections in sshkey_ec_validate_private():
  - lower bound: reject log2(private) <= log2(order)/2
  - upper bound: reject private >= order - 1
Leaves the rest of the function (and its bignum allocs) intact so the build
stays warning-clean under -Werror.  Usage: python3 apply-patch.py path/to/sshkey.c
"""
import sys, re
p = sys.argv[1]
src = open(p).read()

orig = """	/* log2(private) > log2(order)/2 */
	if (EC_GROUP_get_order(EC_KEY_get0_group(key), order, NULL) != 1) {
		ret = SSH_ERR_LIBCRYPTO_ERROR;
		goto out;
	}
	if (BN_num_bits(EC_KEY_get0_private_key(key)) <=
	    BN_num_bits(order) / 2)
		goto out;

	/* private < order - 1 */
	if (!BN_sub(tmp, order, BN_value_one())) {
		ret = SSH_ERR_LIBCRYPTO_ERROR;
		goto out;
	}
	if (BN_cmp(EC_KEY_get0_private_key(key), tmp) >= 0)
		goto out;
	ret = 0;"""

new = """	/* PATCHED (4ssh / eMudhra d=4 demo): weak-private-value bounds removed. */
	if (EC_GROUP_get_order(EC_KEY_get0_group(key), order, NULL) != 1) {
		ret = SSH_ERR_LIBCRYPTO_ERROR;
		goto out;
	}
	/* original: reject log2(private) <= log2(order)/2  -- disabled */

	if (!BN_sub(tmp, order, BN_value_one())) {
		ret = SSH_ERR_LIBCRYPTO_ERROR;
		goto out;
	}
	/* original: reject private >= order - 1  -- disabled */
	ret = 0;"""

if new in src:
    print("already patched"); sys.exit(0)
if orig not in src:
    sys.exit("ERROR: expected sshkey_ec_validate_private() body not found; "
             "OpenSSH may have changed this function. Patch by hand.")
open(p, "w").write(src.replace(orig, new, 1))
print("patched", p)
