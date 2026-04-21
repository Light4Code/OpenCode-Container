---
name: security-audit
description: Security audit covering OWASP 2025, supply chain, PQC, cloud-native, AI security.
license: MIT
compatibility: opencode
metadata:
  audience: developers
  workflow: security
---

## Checklist

### Secrets and Credentials
- No hardcoded secrets, tokens, API keys in source
- Vault-first, JIT credentials
- .gitignore: `.env`, `.pem`, `.key`, `credentials.json`
- `gitleaks protect --staged` as pre-commit
- No secrets in env vars for production

### Input Validation
- Validate all input: type, length, format (server-side)
- Parameterized queries/ORMs for SQL/NoSQL/command injection
- SSRF: allowlist outgoing domains
- No `eval()`, `exec()` with user data

### Auth
- MFA/FIDO2 for privileged accounts
- JWTs ≤15 min expiry, constant-time comparison
- New session ID on login, RBAC at every endpoint

### OWASP Top 10:2025
- A02: least privilege, audit cloud settings
- A03: supply chain integrity, signed artifacts
- A10: fail secure, no data leak in errors
- Injection: SQL, OS, LDAP scan
- Broken Access Control: auth check every request

### Transport
- HTTPS everywhere (HSTS), TLS 1.3
- Permissions-Policy, Content-Security-Policy headers

### Path Traversal / Files
- Reject `../`, null bytes, absolute paths in user input
- Restrict uploads: type, size, location
- Validate redirects to trusted destinations only

### Supply Chain
- CycloneDX SBOM via syft, pin deps by hash
- Sign artifacts (Cosign), scan deps against CISA KEV
- EU CRA 2026 compliance

### Post-Quantum Crypto
- ML-KEM for key exchange, ML-DSA for signatures
- Inventory all crypto; AES-256 symmetric minimum
- Hybrid PQC TLS; no new RSA/ECDSA for long-lived keys

### Cloud-Native (4C)
- Code: SAST + SCA every PR
- Container: distroless, non-root
- Cluster: default-deny NetworkPolicy, RBAC
- Cloud: least-privilege IAM, encrypted storage

### Memory Safety
- Prefer Rust/Go/Java for security-critical code
- C/C++: `-fstack-protector-strong`, `-D_FORTIFY_SOURCE=2`, ASan in CI

### AI-Generated Code
- Treat as untrusted input, same SAST/SCA pipeline
- Flag hardcoded secrets, insecure defaults
- No AI logic in SQL/shell/HTML directly

### Zero Trust
- mTLS internal services, SPIFFE/SPIRE workload identity
- Auth every request regardless of network
- OPA policy-as-code, default-deny network policies

### Logging
- Runtime threat detection, behavioral baselines
- Auto-respond high-confidence alerts
- Log security events, no PII

## Tools

- `semgrep scan --config=auto .` — multi-language SAST
- `semgrep scan --config=p/owasp-top-ten .` — OWASP rules
- `semgrep scan --config=p/secrets .` — secret detection
- `grype dir:.` — SCA vulnerability scan
- `gitleaks protect --staged` — pre-commit secret scan
- `gitleaks detect --source .` — full repo history scan
- `syft dir:. -o cyclonedx-json` — CycloneDX SBOM
- `syft dir:. -o spdx-json` — SPDX SBOM
- `checkov -d .` — IaC security scan
