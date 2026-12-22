#!/usr/bin/env python3
"""Shared helpers for updating OCI Vault secrets in cloud-infra."""

from __future__ import annotations

import base64
import json
import subprocess
import sys
from pathlib import Path

import oci

DEFAULT_TF_DIR = str(Path(__file__).resolve().parent.parent / "terraform" / "oci")


def get_secret_ocid_from_terraform(tf_dir: str, secret_key: str) -> str:
    """Look up a secret OCID from `terraform output -json secret_ocids`."""
    result = subprocess.run(
        ["terraform", f"-chdir={tf_dir}", "output", "-json", "secret_ocids"],
        capture_output=True,
        text=True,
        check=True,
    )
    ocids = json.loads(result.stdout)
    if secret_key not in ocids:
        available = ", ".join(sorted(ocids))
        raise KeyError(
            f"{secret_key!r} not found in terraform output secret_ocids "
            f"(available: {available})"
        )
    return ocids[secret_key]


def mask_ocid(ocid: str) -> str:
    """Return a masked OCID safe for terminal output."""
    if len(ocid) <= 20:
        return ocid
    return f"{ocid[:12]}...{ocid[-6:]}"


def update_vault_secret(
    secret_ocid: str,
    secret_bytes: bytes,
    *,
    profile: str = "DEFAULT",
    stage: str = "CURRENT",
) -> None:
    """Upload a new base64-encoded secret version to OCI Vault."""
    config = oci.config.from_file(profile_name=profile)
    vaults = oci.vault.VaultsClient(config)

    details = oci.vault.models.UpdateSecretDetails(
        secret_content=oci.vault.models.Base64SecretContentDetails(
            content_type="BASE64",
            stage=stage,
            content=base64.b64encode(secret_bytes).decode("utf-8"),
        )
    )
    vaults.update_secret(secret_id=secret_ocid, update_secret_details=details)


def add_common_args(parser) -> None:
    """Add standard OCI Vault CLI flags matching update_git_token.py."""
    parser.add_argument(
        "--secret-ocid",
        help="OCI Vault Secret OCID (auto-detected from terraform output if omitted).",
    )
    parser.add_argument(
        "--tf-dir",
        default=DEFAULT_TF_DIR,
        help=f"Path to Terraform OCI directory (default: {DEFAULT_TF_DIR}).",
    )
    parser.add_argument(
        "--profile",
        default="DEFAULT",
        help="OCI config profile (default: DEFAULT).",
    )
    parser.add_argument(
        "--stage",
        default="CURRENT",
        choices=["CURRENT", "PENDING"],
        help="Vault secret stage (default: CURRENT).",
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Resolve target OCID and validate input without uploading.",
    )
