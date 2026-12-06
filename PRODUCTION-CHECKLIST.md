# Production release checklist

This repository currently carries a **development** Root CA (KIYU Print Setup
DEV). Do not distribute it as a production trust anchor.

Before creating a customer-facing release:

- [ ] Generate a production Root CA offline, with a documented owner and backup.
- [ ] Generate a production QZ signing certificate/key pair; keep the private key
      only on the KIYU backend, never in this repository or CI logs.
- [ ] Replace provision/root-ca.crt and
      provision/kiyu-qz-signing-certificate.txt with the production public
      certificates.
- [ ] Update the certificate labels and the installer AppName/version; remove
      "DEV" from the release filename.
- [ ] Confirm the backend digital-certificate.txt is exactly the public signing
      certificate included here, and that its private key matches the backend
      private-key.pem.
- [ ] Run the Windows/macOS/Linux clean-VM tests, including first QZ prompt,
      silent print, certificate rotation, and uninstall/rollback.
- [ ] Code-sign the Windows installer and notarize the macOS package before
      release. Unsigned builds trigger SmartScreen/Gatekeeper warnings.
- [ ] Publish SHA-256 checksums with the release.
- [ ] Update the KIYU printing guide with the final release URL.
- [ ] Rotate the development CA or explicitly revoke it after migration.

## Release assets

- Windows: Inno Setup executable (x64 + ARM64 capable).
- macOS: archive containing the installer script and public provisioning.
- Linux: archive containing the installer script and public provisioning.
- SHA256SUMS: hashes for every published asset.

The installers are bootstrap utilities: QZ Tray itself is downloaded from the
official QZ GitHub release at install time, not bundled.
