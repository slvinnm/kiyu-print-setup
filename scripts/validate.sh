#!/usr/bin/env bash
# Public-repository validation. Never needs a private key.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

fail() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
log() { printf '== %s\n' "$*"; }

log "JSON and provisioning references"
python3 - <<'PY'
import json
from pathlib import Path

provision = Path("provision")
data = json.loads((provision / "provision.json").read_text())
if not isinstance(data, list) or not data:
    raise SystemExit("provision.json must be a non-empty array")
required = {"ca": "certgen", "cert": "startup"}
seen = set()
for item in data:
    item_type = item.get("type")
    if item_type not in required:
        raise SystemExit(f"unsupported provision type: {item_type}")
    if item.get("phase") != required[item_type]:
        raise SystemExit(f"unexpected phase for {item_type}: {item.get('phase')}")
    path = provision / item["data"]
    if not path.is_file():
        raise SystemExit(f"missing provision file: {path}")
    seen.add(item_type)
if seen != set(required):
    raise SystemExit(f"provision must contain both CA and cert, got {seen}")
print("provision.json and referenced files are valid")
PY

log "Public certificate chain"
if command -v openssl >/dev/null; then
  openssl verify -CAfile provision/root-ca.crt provision/kiyu-qz-signing-certificate.txt
  openssl x509 -in provision/root-ca.crt -noout -text | grep -q "CA:TRUE" || fail "root-ca.crt is not a CA"
else
  fail "openssl is required for certificate validation"
fi

log "No private key material"
if grep -R -n --exclude-dir=.git --exclude-dir=output --exclude-dir=dist \
  -E "BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY" .; then
  fail "private key material found in repository"
fi

log "Shell syntax"
bash -n platforms/macos/install.sh
bash -n platforms/linux/install.sh
if command -v shellcheck >/dev/null; then
  shellcheck platforms/macos/install.sh platforms/linux/install.sh scripts/validate.sh
else
  printf 'shellcheck not installed; syntax checked only\n'
fi

log "Installer references"
grep -q "root-ca.crt" KIYU-Print-Setup.iss || fail "Windows installer does not reference root CA"
grep -q "kiyu-qz-signing-certificate.txt" KIYU-Print-Setup.iss || fail "Windows installer does not reference signing certificate"
grep -q "QzX64Sha256" KIYU-Print-Setup.iss || fail "Windows installer has no pinned checksum"

echo "All public checks passed."
