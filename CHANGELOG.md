# Changelog

All notable changes to this image are documented in this file.
Maintainer: **Daniel G. Cosenza from FNX Labs**.

<!-- changelog:auto -->

## [4.1.0] — 2026-11-29

### Automated Daily Build
- Verified components: Transmission `4.1.0`, Base OS `Debian 13.8 (trixie-slim)`.
- Architectures verified: `linux/amd64, linux/arm64` (native smoke tests + Dive efficiency gate).
- Upstream status: no new upstream release since previous build; refreshed base OS and dependencies.
- Vulnerability gate: **0 fixable findings of any severity** in Trivy and Grype (SBOM scan) (15 upstream-unfixed).
- Published multi-arch digest (Docker Hub + GHCR): `dgcosenza/transmission@sha256:d1ffc110c6ea44a9fba89903cb6195595f3e89e0c563cf8eae5d036ed13cb05f` (Cosign OIDC signed + SPDX/CycloneDX SBOM + SLSA L3 provenance).
---

## [4.1.0] — 2026-11-28

### Automated Daily Build
- Verified components: Transmission `4.1.0`, Base OS `Debian 13.8 (trixie-slim)`.
- Architectures verified: `linux/amd64, linux/arm64` (native smoke tests + Dive efficiency gate).
- Upstream status: no new upstream release since previous build; refreshed base OS and dependencies.
- Vulnerability gate: **0 fixable findings of any severity** in Trivy and Grype (SBOM scan) (15 upstream-unfixed).
- Published multi-arch digest (Docker Hub + GHCR): `dgcosenza/transmission@sha256:0521a037caaf0931f19ffe7fdb01b114f40437a3f67b088fc3e974bdf6dfebe0` (Cosign OIDC signed + SPDX/CycloneDX SBOM + SLSA L3 provenance).

---

## [4.1.0] — 2026-11-28

### Added
- Initial hardened multi-arch (`linux/amd64`, `linux/arm64`) Debian 13 (`trixie-slim`) Transmission `4.1.0` image with rootless execution, secret-file RPC authentication, WebUI `HEALTHCHECK`, Cosign OIDC signing, SPDX/CycloneDX SBOMs, and SLSA Build L3 provenance.
