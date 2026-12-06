# Security policy — KIYU Print Setup

## What this package contains

The repository and release artifacts contain **public** material only:

- the KIYU QZ Root CA certificate,
- the KIYU QZ signing certificate (public half of the backend key),
- provisioning metadata.

They must never contain:

- the Root CA private key,
- the QZ signing private key,
- any private key passphrase,
- a PFX/P12 bundle,
- a customer-specific credential.

The QZ signing private key stays on the KIYU backend and is used only by the
signing endpoint. The Root CA private key must stay offline in the organisation's
PKI custody.

## Root CA scope

The installer adds the KIYU Root CA as a trusted root for QZ Tray's local WSS
certificate (authcert.override). It does **not** install the Root CA into the
Windows/macOS/Linux system trust store. A CI check verifies the public
certificate chain and rejects private-key material.

Do not publish a development Root CA to customers. A development CA whose private
key has ever been on a developer machine is not suitable for production trust.
Replace it with a separately generated production CA and publish a new release.

## Reporting a vulnerability

Open a private security advisory on the GitHub repository, or contact the KIYU
maintainers through the support channel. Do not include private keys, customer
data, or production credentials in a public issue.

## Download integrity

The installer downloads QZ Tray only from the official pinned GitHub release URL
and verifies the SHA-256 before executing it. Do not change the installer to
resolve the latest version dynamically at customer install time.
