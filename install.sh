#!/bin/sh
set -eu

# Bootstrap installer for the public RemoPilot macOS release.
# It verifies the release checksum and runs the compatibility archive installer.
# For the graphical installation, download the signed DMG from the release.

REPO="remopilot/remopilot"
VERSION="1.4.16"

DRY_RUN=0
case "${1:-}" in
  "") ;;
  --dry-run)
    DRY_RUN=1
    ;;
  *)
    echo "Usage: $0 [--dry-run]" >&2
    exit 2
    ;;
esac

case "$(uname -s)" in
  Darwin) ;;
  *)
    echo "RemoPilot ${VERSION} provides macOS packages only." >&2
    exit 1
    ;;
esac

case "$(uname -m)" in
  arm64)
    TARGET="darwin-arm64"
    ;;
  x86_64)
    TARGET="darwin-x64"
    ;;
  *)
    echo "Unsupported Mac architecture: $(uname -m)" >&2
    exit 1
    ;;
esac

BASE="https://github.com/${REPO}/releases/download/v${VERSION}"
STEM="remopilot-${VERSION}-${TARGET}"
TMPDIR_ROOT="${TMPDIR:-/tmp}"
TMP="$(mktemp -d "${TMPDIR_ROOT%/}/remopilot-install.XXXXXX")"
cleanup() {
  rm -rf "$TMP"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

curl -fL --retry 3 --retry-delay 2 -o "${TMP}/SHA256SUMS" "${BASE}/SHA256SUMS"
PACKAGE="${STEM}.tar.gz"
echo "Downloading ${PACKAGE}..."
curl -fL --retry 3 --retry-delay 2 -o "${TMP}/${PACKAGE}" "${BASE}/${PACKAGE}"

(
  cd "$TMP"
  awk -v name="$PACKAGE" '$2 == name { print; found++ } END { if (found != 1) exit 1 }' SHA256SUMS > selected.sha256
  shasum -a 256 -c selected.sha256
)

if [ "$DRY_RUN" -eq 1 ]; then
  echo "Verified ${PACKAGE} and SHA256SUMS. Dry run: installation was not started."
  exit 0
fi

echo "Installing RemoPilot ${VERSION} (${TARGET})..."
tar -xzf "$TMP/$PACKAGE" -C "$TMP"
SOURCE="$TMP"
(
  cd "$SOURCE"
  sh ./install.sh
)

echo "Run 'remopilot setup' to pair this Mac."
