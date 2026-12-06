# Security Policy

## Supported versions

Security fixes are applied to the current maintained version on the `main` branch and to the latest published release, if releases are available.

Older commits and unmaintained forks may not receive security updates.

## Reporting a vulnerability

Please do not publish exploitable vulnerabilities, credentials, private model URLs or sensitive logs in a public issue.

Use GitHub's **Report a vulnerability** feature (Private Vulnerability Reporting) on this repository when available. If it is not enabled, contact the maintainer through the contact details on [firstever.tech](https://www.firstever.tech/) and include:

- A concise description of the vulnerability.
- Affected file, function or workflow.
- Reproduction steps or a proof of concept.
- Potential impact and any suggested mitigation.
- Whether the issue is known to affect the current version.

Please allow reasonable time for investigation and a fix before public disclosure.

## Security scope

The installer performs operations with meaningful system impact:

- Installs development tools through `winget` when required.
- Clones and builds upstream source code.
- Downloads model files and verifies their advertised size and SHA-256 hash.
- Creates Python environments and installs upstream Python requirements.
- Starts a local inference server through the Strata runtime.
- Writes build files, model data, configurations and logs to the selected root directory.

Review the installer and upstream project sources before execution. Run it only on systems where you are authorized to install software and allocate the required storage.

## Current verification boundaries

The current script verifies downloaded model files against metadata obtained from the Hugging Face repository. This protects against incomplete or corrupted transfers when the metadata is authentic and available.

The current script does **not** implement:

- A signed PowerShell script or signed release package.
- A published self-hash check for the installer script.
- A formal software supply-chain attestation.
- A security audit of Strata, Python dependencies, CUDA or model repositories.

Do not interpret download hash verification as proof that upstream content is benign.

## Secrets and logs

The current installer workflow does not require API keys. If future integrations introduce credentials:

- Do not pass secrets as command-line arguments.
- Do not commit credentials or local `.env` files.
- Do not include tokens in issue attachments or logs.
- Prefer operating-system-protected secret storage.

Before sharing logs, review them for usernames, local paths and other identifying or sensitive information.

## Third-party components

Strata, CUDA Toolkit, Visual Studio Build Tools, Python packages and model files are maintained/distributed by their respective publishers. Their security policies and licenses apply independently.
