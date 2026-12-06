#!/usr/bin/env bash
# KIYU Print Setup — Linux installer helper.
#
# Installs the pinned QZ Tray .run package system-wide, then provisions KIYU's
# public Root CA and public signing certificate for silent browser printing.
# Never put private keys in this package.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROVISION_DIR="$ROOT_DIR/provision"
QZ_VERSION="2.3.0"
QZ_FILE_VERSION="2.3.0+1"
QZ_DIR="/opt/qz-tray"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

log() { printf '\n[KIYU] %s\n' "$*"; }
fail() { printf '\n[KIYU] ERROR: %s\n' "$*" >&2; exit 1; }

[[ "$(uname -s)" == "Linux" ]] || fail "Skrip ini hanya untuk Linux."
[[ -d "$PROVISION_DIR" ]] || fail "Folder provision/ tidak ditemukan di paket."
command -v curl >/dev/null || fail "curl tidak tersedia."
command -v sha256sum >/dev/null || fail "sha256sum tidak tersedia."

if [[ "$(id -u)" -eq 0 ]]; then
  SUDO=()
else
  SUDO=(sudo)
  log "Skrip membutuhkan administrator (sudo) untuk memasang QZ Tray."
fi

arch="$(uname -m)"
case "$arch" in
  x86_64|amd64)
    asset="qz-tray-${QZ_FILE_VERSION}-x86_64.run"
    sha256="7860322099e83b36a3d6db59a5c1a406dfb8749b15ac78c1f67744dd207e9bde"
    ;;
  aarch64|arm64)
    asset="qz-tray-${QZ_FILE_VERSION}-arm64.run"
    sha256="f441f3ae254cf5789f2369d0335e052f5d68e7fecfcb7a0aa2bd2c53401b405f"
    ;;
  riscv64)
    asset="qz-tray-${QZ_FILE_VERSION}-riscv64.run"
    sha256="435f327d77546cb9af56daae270c4a94cab021bc85ffc30a643ade457f8a6ca7"
    ;;
  *)
    fail "Arsitektur Linux tidak didukung: $arch"
    ;;
esac

url="https://github.com/qzind/tray/releases/download/v${QZ_VERSION}/${asset}"
package="$TMP_DIR/$asset"

log "Mengunduh QZ Tray ${QZ_VERSION} dari GitHub resmi..."
curl --fail --location --retry 3 --proto '=https' --tlsv1.2 --output "$package" "$url"

actual="$(sha256sum "$package" | awk '{print $1}')"
[[ "$actual" == "$sha256" ]] || fail "SHA-256 QZ Tray tidak cocok. Unduhan dibatalkan."
log "Checksum QZ Tray cocok."

log "Memasang QZ Tray (silent system install)..."
# The official .run installer is a Makeself script; it installs to /opt/qz-tray.
"${SUDO[@]}" bash "$package"

[[ -x "$QZ_DIR/qz-tray" ]] || fail "QZ Tray tidak ditemukan di $QZ_DIR setelah instalasi."

log "Memasang provisioning KIYU..."
"${SUDO[@]}" mkdir -p "$QZ_DIR/provision"
"${SUDO[@]}" cp "$PROVISION_DIR/provision.json" "$QZ_DIR/provision/provision.json"
"${SUDO[@]}" cp "$PROVISION_DIR/root-ca.crt" "$QZ_DIR/provision/root-ca.crt"
"${SUDO[@]}" cp "$PROVISION_DIR/kiyu-qz-signing-certificate.txt" "$QZ_DIR/provision/kiyu-qz-signing-certificate.txt"

log "Menyiapkan trust Root CA QZ..."
pkill -f "$QZ_DIR/qz-tray" 2>/dev/null || true
"${SUDO[@]}" "$QZ_DIR/qz-tray" certgen

log "QZ Tray dan provisioning selesai."
cat <<'EOF'

Langkah berikutnya:
1. Jalankan QZ Tray dari menu aplikasi Linux (atau /opt/qz-tray/qz-tray).
2. Buka KIYU -> Printing -> Hubungkan QZ Tray.
3. Pilih printer yang benar, assign "Tiket antrean", lalu test print.
4. QZ Tray harus berjalan di komputer ini; jangan memasangnya di server KIYU.

Jika QZ Tray dijalankan sebagai service/headless, pastikan user yang mencetak
memiliki allowed.dat yang sesuai. Jalankan QZ minimal sekali sebagai user tersebut.
EOF
