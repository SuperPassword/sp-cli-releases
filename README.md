# Super Password CLI releases

This repository publishes the release binaries of the Super Password CLI (`sp`). The application source is maintained separately.

[Download v0.1.0-preview.1](https://github.com/SuperPassword/sp-cli-releases/releases/tag/v0.1.0-preview.1)

> **Development preview.** Super Password has not had an independent security audit. Use only synthetic test credentials. Do not store real secrets.

## Release assets

| Asset | Platform |
| --- | --- |
| `sp-darwin-arm64` | macOS, Apple silicon (arm64) |
| `sp-linux-x64` | Linux, x64, glibc |
| `SHA256SUMS` | SHA-256 checksums of the two binaries |

Each binary is a standalone executable. It is built with the Bun 1.5 ahead-of-time compiler. You do not need Bun to run it. The Linux binary is built for glibc. This release has no musl build (for example, for Alpine).

## Install in CI

Use the [GitHub composite action](action.yml) or [GitLab job template](ci/gitlab.yml) to put `sp` on the job's PATH. The installer tag `setup-v1.0.0` pins CLI `v0.1.0-preview.1`. The CLI release tag alone does not contain these templates.

Use a Linux x86-64 glibc runner or a native Apple silicon macOS runner. Install `sh`, `curl`, CA certificates, `mktemp` and either `sha256sum` or `shasum`. The runner needs HTTPS access to GitHub release downloads. Each job downloads into a new directory and checks the pinned SHA-256 before running the binary. No sudo, Bun, GitHub CLI, account or secret is required to install.

### GitHub Actions

```yaml
name: Check Super Password CLI
on: workflow_dispatch
permissions: {}
jobs:
  check:
    runs-on: [self-hosted, linux, x64]
    steps:
      - uses: SuperPassword/sp-cli-releases@setup-v1.0.0
        id: setup
      - run: sp --version
```

For Apple silicon use `runs-on: [self-hosted, macOS, ARM64]`. You can use the full installer commit SHA in place of the tag. The action accepts `with.version` and returns `steps.setup.outputs.path` (absolute executable path) and `steps.setup.outputs.version` (CLI tag). Only the pinned version is accepted. The runner cleans its temporary directory.

### GitLab CI/CD

```yaml
include:
  - remote: 'https://raw.githubusercontent.com/SuperPassword/sp-cli-releases/setup-v1.0.0/ci/gitlab.yml'
    integrity: 'sha256-UKgwDEBzzcC3/97jEsQ+ytUOiZy++c+VJfcXUH31kv0='

check-sp:
  extends: .setup-sp
  script:
    - sp --version
```

GitLab must be able to fetch the public include. Add your runner tags or job image as needed. [GitLab 17.9 and later support integrity](https://docs.gitlab.com/ci/yaml/#includeintegrity). On older instances remove the integrity line and pin the URL to the installer commit SHA.

The template uses `SP_SETUP_VERSION` and installs under `$CI_PROJECT_DIR/.sp-cli-$CI_JOB_ID`. Its `after_script` removes the installation. If you define your own `before_script` or `after_script`, keep the corresponding setup and cleanup commands with [GitLab references](https://docs.gitlab.com/ci/yaml/yaml_optimization/#reference-tags).

```yaml
my-job:
  extends: .setup-sp
  before_script:
    - !reference [.setup-sp, before_script]
    - sp --version
  script:
    - sp status
  after_script:
    - !reference [.setup-sp, after_script]
```

Set `SP_SERVER` for jobs that call a server. Provide application and Access credentials only in trusted jobs that need them. Use protected, masked variables on GitLab or step-scoped secrets on GitHub. Avoid printing secrets or enabling shell tracing.

### Maintainers

Update the pinned digests in `ci/install.sh`, the action and template defaults, and regenerate with `sh ci/render-gitlab.sh > ci/gitlab.yml`. Update the include URL and integrity hash together. Run `python3 ci/test.py` with PyYAML on both platforms to exercise the shell commands, actual downloads and error handling.

## Download

Use the GitHub CLI. Always give the repository explicitly. Download into a new, empty directory.

macOS arm64:

```sh
gh release download v0.1.0-preview.1 \
  --repo SuperPassword/sp-cli-releases \
  --dir sp-v0.1.0-preview.1 \
  --pattern sp-darwin-arm64 \
  --pattern SHA256SUMS
cd sp-v0.1.0-preview.1
```

Linux x64:

```sh
gh release download v0.1.0-preview.1 \
  --repo SuperPassword/sp-cli-releases \
  --dir sp-v0.1.0-preview.1 \
  --pattern sp-linux-x64 \
  --pattern SHA256SUMS
cd sp-v0.1.0-preview.1
```

## Verify the checksum before you install

Do this step before you install or run the binary. If the check fails, delete the file and do not run it.

macOS arm64:

```sh
grep ' sp-darwin-arm64$' SHA256SUMS | shasum -a 256 -c -
```

Linux x64:

```sh
grep ' sp-linux-x64$' SHA256SUMS | sha256sum -c -
```

The output must end with `OK`. The checksum shows that the file matches the `SHA256SUMS` file of the release. It does not prove who published the release.

## Install

Install only after the checksum check passes. The examples use `~/.local/bin`. Make sure that directory is in your `PATH`.

macOS arm64:

```sh
mkdir -p ~/.local/bin
install -m 0755 sp-darwin-arm64 ~/.local/bin/sp
```

Linux x64:

```sh
mkdir -p ~/.local/bin
install -m 0755 sp-linux-x64 ~/.local/bin/sp
```

## Connect to your server

Set `SP_SERVER` to the HTTPS address of your Super Password server. Then check the connection:

```sh
export SP_SERVER=https://vault.example.org
sp status
```

You can also give the address with `--server <origin>`. Use a trusted HTTPS address for every remote server. Use the CLI with a server of the same release.

## Credentials

Give credentials to `sp` only through environment variables from a trusted source, such as your secret manager or your CI secret store. The CLI does not load a `.env` file from the current directory.

| Variable | Use |
| --- | --- |
| `SP_ACCESS_CLIENT_ID` | Optional. Set it together with `SP_ACCESS_CLIENT_SECRET`, or set neither. |
| `SP_ACCESS_CLIENT_SECRET` | Optional. Set it together with `SP_ACCESS_CLIENT_ID`, or set neither. |
| `SP_SERVICE_ACCOUNT_TOKEN` | Service account token. This is a separate credential. It is not part of the access client pair. |

Set the Access pair only for a trusted HTTPS origin. Both health and RPC requests send the pair. The server must have a matching Cloudflare Access Service Auth policy. The client refuses redirects.

- Do not put secrets in command-line arguments.
- Do not keep secrets in shell history, scripts, or logs.
- Turn off shell tracing (`set +x`) before you handle secrets.
- Unset the variables when you no longer need them.

## Release notes

See [RELEASE.md](RELEASE.md).
