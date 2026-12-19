#!/bin/sh
# Install into a fresh job directory. Print only its absolute path on stdout.
set -eu
fail() { printf '%s\n' "$1" >&2; exit 1; }
version=${1:-v0.1.0-preview.1}
platform="$(uname -s)-$(uname -m)"
case "$version/$platform" in
  v0.1.0-preview.1/Darwin-arm64)
    asset=sp-darwin-arm64
    digest=b7a5121c8153784d38a1212e76e6da11f24a46f046078ce230881ac10272167c ;;
  v0.1.0-preview.1/Linux-x86_64)
    asset=sp-linux-x64
    digest=34103ea7ce1ddf25ac4605a38bb5cfc87e2b7ca93321b132411578d9271048a7 ;;
  v0.1.0-preview.1/*) fail "Unsupported runner. Use Linux x64 (glibc) or macOS arm64." ;;
  *) fail "Unsupported sp version. Use a release pinned by this installer." ;;
esac
root=${2:?Missing job temporary directory}
case "$root" in /*) ;; *) fail "Expected an absolute job directory." ;; esac
case "$root" in *:*|*'
'*|*"$(printf '\r')"*) fail "Invalid job directory." ;; esac
umask 077
dir=$(mktemp -d "$root/sp-cli.XXXXXXXX")
cd "$dir"
trap 'rm -f ./download ./sp; cd /; rmdir "$dir" || :' EXIT
url="https://github.com/SuperPassword/sp-cli-releases/releases/download/$version/$asset"
curl -q --proto '=https' --proto-redir '=https' --fail --silent --show-error --location \
  --retry 3 --connect-timeout 15 --max-time 180 --output download "$url"
if command -v sha256sum >/dev/null 2>&1; then
  actual=$(sha256sum download)
else
  actual=$(shasum -a 256 download)
fi
[ "${actual%% *}" = "$digest" ] || fail "sp checksum mismatch"
chmod 700 download
mv download sp
installed=$(./sp --version)
[ "$installed" = "${version#v}" ] || fail "Unexpected sp version"
trap - EXIT
printf '%s\n' "$dir"
