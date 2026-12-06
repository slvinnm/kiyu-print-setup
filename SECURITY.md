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

The public Root CA in this repository is the trust anchor used by release v1.0.0.
Its private key must be kept offline and must never be published. If the CA is
rotated, publish a new installer release and rotate the backend signing key and
certificate together.

## Reporting a vulnerability

Open a private security advisory on the GitHub repository, or contact the KIYU
maintainers through the support channel. Do not include private keys, customer
data, or production credentials in a public issue.

## Download integrity

The installer downloads QZ Tray only from the official pinned GitHub release URL
and verifies the SHA-256 before executing it. Do not change the installer to
resolve the latest version dynamically at customer install time.
