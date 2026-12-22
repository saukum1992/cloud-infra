#!/usr/bin/env python3
"""Update the free-watch-agent-env secret in the cloud-infra OCI Vault."""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

from _oci_vault import (
    add_common_args,
    get_secret_ocid_from_terraform,
    mask_ocid,
    update_vault_secret,
)

SECRET_KEY = "free-watch-agent-env"


def main() -> int:
    parser = argparse.ArgumentParser(
        description=f"Update the {SECRET_KEY} secret in OCI Vault."
    )
    parser.add_argument(
        "--env-file",
        type=Path,
        required=True,
        help="Path to local .env file to upload.",
    )
    add_common_args(parser)
    args = parser.parse_args()

    if not args.env_file.is_file():
        print(f"Error: .env file not found: {args.env_file}", file=sys.stderr)
        return 1

    raw_bytes = args.env_file.read_bytes()
    if not raw_bytes.strip():
        print(f"Error: .env file is empty: {args.env_file}", file=sys.stderr)
        return 1

    secret_ocid = args.secret_ocid or get_secret_ocid_from_terraform(
        args.tf_dir, SECRET_KEY
    )
    if args.dry_run:
        print(f"[dry-run] Would update {SECRET_KEY} ({mask_ocid(secret_ocid)})")
        return 0

    update_vault_secret(
        secret_ocid, raw_bytes, profile=args.profile, stage=args.stage
    )
    print(f"Updated {SECRET_KEY} secret: {mask_ocid(secret_ocid)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
