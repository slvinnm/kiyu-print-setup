#!/usr/bin/env bash
# KIYU Print Setup — macOS installer helper.
#
# Installs the pinned QZ Tray .pkg, then installs KIYU's public provisioning:
#   - Root CA for QZ's local WSS certificate (authcert.override)
#   - Public signing certificate for allowed.dat (silent browser printing)
#
# Never place the QZ signing private key or the Root CA private key here.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROVISION_DIR="$ROOT_DIR/provision"
QZ_VERSION="2.3.0"
QZ_FILE_VERSION="2.3.0+1"
QZ_APP="/Applications/QZ Tray.app"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

log() { printf '\n[KIYU] %s\n' "$*"; }
fail() { printf '\n[KIYU] ERROR: %s\n' "$*" >&2; exit 1; }

[[ "$(uname -s)" == "Darwin" ]] || fail "Skrip ini hanya untuk macOS."
[[ -d "$PROVISION_DIR" ]] || fail "Folder provision/ tidak ditemukan di paket."
command -v curl >/dev/null || fail "curl tidak tersedia."
command -v installer >/dev/null || fail "installer macOS tidak tersedia."

if [[ "$(id -u)" -eq 0 ]]; then
  SUDO=()
else
  SUDO=(sudo)
  log "Skrip membutuhkan administrator untuk memasang QZ Tray dan provisioning."
fi

arch="$(uname -m)"
case "$arch" in
  arm64)
    asset="qz-tray-${QZ_FILE_VERSION}-arm64.pkg"
    sha256="18243ea01f500b03668c4ca0a59e343cd79bd5d2e19d050cb2f7871907fb5104"
    ;;
  x86_64)
    asset="qz-tray-${QZ_FILE_VERSION}-x86_64.pkg"
    sha256="36e86768710cc7eabd51615a9da8694ed6bead747c576eab958b760d5ff6d29d"
    ;;
  *)
    fail "Arsitektur macOS tidak didukung: $arch"
    ;;
esac

url="https://github.com/qzind/tray/releases/download/v${QZ_VERSION}/${asset}"
pkg="$TMP_DIR/$asset"

log "Mengunduh QZ Tray ${QZ_VERSION} dari GitHub resmi..."
curl --fail --location --retry 3 --proto '=https' --tlsv1.2 --output "$pkg" "$url"

actual="$(shasum -a 256 "$pkg" | awk '{print $1}')"
[[ "$actual" == "$sha256" ]] || fail "SHA-256 QZ Tray tidak cocok. Unduhan dibatalkan."
log "Checksum QZ Tray cocok."

log "Memasang QZ Tray..."
"${SUDO[@]}" installer -pkg "$pkg" -target /
[[ -d "$QZ_APP" ]] || fail "QZ Tray tidak ditemukan setelah instalasi."

log "Memasang provisioning KIYU..."
"${SUDO[@]}" mkdir -p "$QZ_APP/Contents/Resources/provision"
"${SUDO[@]}" cp "$PROVISION_DIR/provision.json" "$QZ_APP/Contents/Resources/provision/provision.json"
"${SUDO[@]}" cp "$PROVISION_DIR/root-ca.crt" "$QZ_APP/Contents/Resources/provision/root-ca.crt"
"${SUDO[@]}" cp "$PROVISION_DIR/kiyu-qz-signing-certificate.txt" "$QZ_APP/Contents/Resources/provision/kiyu-qz-signing-certificate.txt"

log "Menyiapkan trust Root CA QZ..."
pkill -f "$QZ_APP/Contents/MacOS/QZ Tray" 2>/dev/null || true
"${SUDO[@]}" "$QZ_APP/Contents/MacOS/QZ Tray" certgen

log "Membuka QZ Tray untuk pengguna saat ini..."
open -a "QZ Tray" 2>/dev/null || true

cat <<'EOF'

[KIYU] Selesai.

Langkah berikutnya:
1. Pastikan QZ Tray berjalan di tray macOS.
2. Buka KIYU -> Printing -> Hubungkan QZ Tray.
3. Setujui prompt QZ jika masih muncul pada instalasi pertama.
4. Pilih printer yang benar, assign "Tiket antrean", lalu test print.

QZ Tray harus berjalan di komputer ini. Jangan memasang QZ di server KIYU.
EOF
