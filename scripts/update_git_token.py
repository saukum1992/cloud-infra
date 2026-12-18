#!/usr/bin/env python3
"""Update the shared git-token secret in the cloud-infra OCI Vault."""

import argparse
import base64
import getpass
import subprocess
import sys

import oci


def get_secret_ocid_from_terraform(tf_dir: str) -> str:
    result = subprocess.run(
        ["terraform", f"-chdir={tf_dir}", "output", "-json", "secret_ocids"],
        capture_output=True,
        text=True,
        check=True,
    )
    import json

    ocids = json.loads(result.stdout)
    if "git-token" not in ocids:
        raise KeyError("git-token not found in terraform output secret_ocids")
    return ocids["git-token"]


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Update the shared git-token secret in OCI Vault."
    )
    parser.add_argument(
        "--secret-ocid",
        help="OCI Vault Secret OCID (auto-detected from terraform output if omitted).",
    )
    parser.add_argument(
        "--tf-dir",
        default="terraform/oci",
        help="Path to Terraform OCI directory (default: terraform/oci).",
    )
    parser.add_argument(
        "--profile",
        default="DEFAULT",
        help="OCI config profile (default: DEFAULT).",
    )
    args = parser.parse_args()

    secret_ocid = args.secret_ocid or get_secret_ocid_from_terraform(args.tf_dir)
    token = getpass.getpass("Enter GitHub token: ").strip()
    if not token:
        print("Error: token cannot be empty.", file=sys.stderr)
        return 1

    config = oci.config.from_file(profile_name=args.profile)
    vaults = oci.vault.VaultsClient(config)

    details = oci.vault.models.UpdateSecretDetails(
        secret_content=oci.vault.models.Base64SecretContentDetails(
            content_type="BASE64",
            content=base64.b64encode(token.encode("utf-8")).decode("utf-8"),
        )
    )
    vaults.update_secret(secret_id=secret_ocid, update_secret_details=details)
    print(f"Updated git-token secret: {secret_ocid}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
