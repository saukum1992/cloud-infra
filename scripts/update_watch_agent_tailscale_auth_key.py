#!/usr/bin/env python3
"""Update the free-watch-agent-tailscale-auth-key secret in the cloud-infra OCI Vault."""

from __future__ import annotations

import argparse
import getpass
import sys

from _oci_vault import (
    add_common_args,
    get_secret_ocid_from_terraform,
    mask_ocid,
    update_vault_secret,
)

SECRET_KEY = "free-watch-agent-tailscale-auth-key"


def main() -> int:
    parser = argparse.ArgumentParser(
        description=f"Update the {SECRET_KEY} secret in OCI Vault."
    )
    add_common_args(parser)
    args = parser.parse_args()

    secret_ocid = args.secret_ocid or get_secret_ocid_from_terraform(
        args.tf_dir, SECRET_KEY
    )
    value = getpass.getpass("Enter watch-agent Tailscale auth key: ").strip()
    if not value:
        print("Error: Tailscale auth key cannot be empty.", file=sys.stderr)
        return 1

    if args.dry_run:
        print(f"[dry-run] Would update {SECRET_KEY} ({mask_ocid(secret_ocid)})")
        return 0

    update_vault_secret(
        secret_ocid, value.encode("utf-8"), profile=args.profile, stage=args.stage
    )
    print(f"Updated {SECRET_KEY} secret: {mask_ocid(secret_ocid)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
