# Release v1 checklist

Use this checklist before publishing or rotating the KIYU Print Setup release.

## Certificate and keys

- [ ] Confirm provision/root-ca.crt is the Root CA intended for this release.
- [ ] Confirm provision/kiyu-qz-signing-certificate.txt matches the backend
      digital-certificate.txt and its private key.
- [ ] Confirm no private key, passphrase, PFX/P12, or customer credential is in
      the repository or CI logs.
- [ ] Keep the Root CA private key offline with documented custody and backup.
- [ ] For certificate rotation, publish a new installer release and update the
      backend signing material together.

## Build and release

- [ ] Run scripts/validate.sh.
- [ ] Compile KIYU-Print-Setup.iss with Inno Setup 7.
- [ ] Test install, upgrade, repeat install, and rollback on clean Windows x64
      and ARM64 machines.
- [ ] Test macOS Intel/Apple Silicon and Linux x86_64/ARM64 where supported.
- [ ] Publish SHA-256 checksums with the release.
- [ ] Verify the Windows SmartScreen instructions in README and the printing
      guide.
- [ ] Code-sign the Windows installer and notarize macOS artifacts when signing
      credentials are available. Release v1.0.0 is unsigned and will show
      SmartScreen/Gatekeeper warnings.
- [ ] Update the KIYU printing guide with the final release tag.

## Release assets

- Windows: Inno Setup executable (x64 + ARM64 capable).
- macOS: archive containing the installer script and public provisioning.
- Linux: archive containing the installer script and public provisioning.
- SHA256SUMS: hashes for every published asset.

The installers are bootstrap utilities: QZ Tray itself is downloaded from the
official QZ GitHub release at install time, not bundled.
