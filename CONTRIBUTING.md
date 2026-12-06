# Contributing to Strata AVX Installer

Thank you for considering a contribution.

The project automates a hardware-sensitive build and model-preparation workflow. Contributions should favour reproducibility, explicit compatibility boundaries and verifiable diagnostics over assumptions.

## Before opening an issue or pull request

1. Search existing issues and pull requests.
2. For a proposed behaviour change, open an issue or discussion first.
3. Test on a clean or clearly documented Windows environment.
4. Include exact hardware, software versions and relevant logs.
5. Never attach API tokens, Hugging Face tokens, credentials or other secrets.

## Useful contribution areas

- AVX-only CPU compatibility testing.
- NVIDIA GPU / compute capability coverage.
- CUDA Toolkit and driver compatibility.
- Visual Studio Build Tools, CMake and Ninja detection.
- Python environment reliability.
- Resumable download and SHA-256 verification handling.
- Model-family integration, including tokenizer and expert-pack preparation.
- Launcher reliability and error reporting.
- Documentation and reproducible benchmark reports.

## PowerShell contribution guidelines

- Keep compatibility with Windows PowerShell 5.1 unless a change explicitly raises the minimum version.
- Use terminating errors for failed mandatory operations and provide actionable error messages.
- Quote paths safely; test paths containing spaces.
- Avoid hard-coded user-specific paths.
- Do not silently ignore failed downloads, hash mismatches, compiler errors or missing runtime files.
- Keep downloads resumable where practical.
- Validate remote file size and SHA-256 before treating a download as complete.
- Do not log secrets or sensitive environment values.
- Preserve the installer's ability to be rerun after an interrupted setup.
- Keep hardware gates explicit. Do not weaken them merely to make a test pass.

## Model integration requirements

A pull request adding a model family should document and validate:

- Upstream model repository and exact file/revision identifiers.
- Model architecture and GGUF compatibility.
- Required shards and shared-file handling.
- Tokenizer files and preparation steps.
- Trunk conversion or split procedure, if required.
- Expert pack/profile generation, if required.
- Runtime arguments and context/KV configuration.
- Vision or multimodal dependencies, if applicable.
- Model licensing and redistribution restrictions.
- A clean installation test and a repeat-run test.

Do not describe a model as supported solely because its files can be downloaded.

## Benchmark submissions

Include at least:

- CPU model and instruction-set support.
- GPU model, VRAM and driver version.
- RAM capacity and channel configuration, where known.
- Motherboard/PCIe link information, where relevant.
- Windows build.
- Strata version, engine version and CUDA Toolkit version.
- Model repository, quantization and exact model files.
- Context length and relevant runtime settings.
- Separate prefill and decode measurements.
- Whether the result is a single run, average or range.

Do not combine prompt-processing throughput and generation throughput into one number.

## Pull request process

1. Fork the repository and create a focused branch.
2. Keep changes limited to one feature or fix where practical.
3. Update `CHANGELOG.md`.
4. Update `README.md` and `KNOWN_ISSUES.md` when behaviour or limitations change.
5. Test the changed path and describe the test environment.
6. Submit a pull request using the repository template.

## Security-sensitive changes

Do not publish vulnerabilities in a public issue. Follow [SECURITY.md](SECURITY.md).

## Scope and licensing

By submitting a contribution, you agree that it may be distributed under the repository's MIT License. Ensure that you have the right to contribute all submitted code and documentation.

Thank you for helping improve compatibility and reliability.
