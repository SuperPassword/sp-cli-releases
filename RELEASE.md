# Super Password CLI v0.1.0-preview.1

First public preview of the Super Password CLI (`sp`).

> **Development preview.** Super Password has not had an independent security audit. Use only synthetic test credentials.

## Assets

- `sp-darwin-arm64`: macOS, Apple silicon
- `sp-linux-x64`: Linux x64, glibc
- `SHA256SUMS`: SHA-256 checksums

The binaries are standalone and built with the Bun 1.5 ahead-of-time compiler. Bun is not needed at runtime. Verify the checksum before you install. See the [installation instructions](https://github.com/SuperPassword/sp-cli-releases#readme).

## Included

- Items in 20 categories.
- Read a field by its label or section with `sp read`. Download a file with `sp item attachment get`.
- Cloudflare Access service authentication for health checks and API calls. Supply both `SP_ACCESS_CLIENT_ID` and `SP_ACCESS_CLIENT_SECRET` through the environment.
- Custom fields, sections, URLs, and tags in item templates.
- Attachments: up to 1 MiB each and up to 10 per item.
- TOTP codes.
- Item history and restore from trash.
- `sp://` secret references with `read`, `inject`, and `run`.
- Service accounts with per-vault access, through `SP_SERVICE_ACCOUNT_TOKEN`.
- `sp status` to check the server connection. Set the server with `SP_SERVER` or `--server`.

## Limits

- Attachment content is stored inside the vault ciphertext and its history. Each vault has a ciphertext limit of 6 million encoded characters, including all history. If a write goes over the limit, it fails and the old data stays.
- Use the CLI with a server of the same release.
