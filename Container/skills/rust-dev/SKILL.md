---
name: rust-dev
description: Rust best practices, toolchain, formatting, linting, testing, dependency auditing, error handling.
license: MIT
compatibility: opencode
metadata:
  audience: developers
  workflow: rust
---

> Rust toolchain not pre-installed in local container. Install:
> `curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh`

## Setup

```bash
rustup component add rustfmt clippy rust-analyzer rust-src
cargo install cargo-deny cargo-audit cargo-nextest cargo-machete sccache --locked
```

## Container Build Config

`.cargo/config.toml` at workspace root, **before first build** (2-5x faster):

```toml
[build]
target-dir = "/var/tmp/cargo-target"
rustc-wrapper = "sccache"
[net]
git-fetch-with-cli = true
```

Environment: `CARGO_HOME=/usr/local/cargo`, `RUSTC_WRAPPER=sccache`, `SCCACHE_DIR=/var/tmp/sccache`, `CARGO_TARGET_DIR=/var/tmp/cargo-target`

## Workspace

Virtual workspace (`[workspace]` only, no `[package]`):

```toml
[workspace]
members = ["crates/*"]
resolver = "2"   # REQUIRED
[workspace.dependencies]
tokio = { version = "1", features = ["full"] }
serde = { version = "1", features = ["derive"] }
anyhow = "1"
thiserror = "2"
[workspace.lints.rust]
unsafe_code = "forbid"
[workspace.lints.clippy]
pedantic = { level = "warn", priority = -1 }
enum_glob_use = "deny"
unwrap_used = "warn"
[profile.dev.package."*"]
opt-level = 2
```

Crates inherit: `[lints] workspace = true`

## Config Files

`rustfmt.toml`: `edition = "2021"`, `max_width = 100`, `imports_granularity = "Crate"`, `group_imports = "StdExternalCrate"`

`clippy.toml`: `cognitive-complexity-threshold = 15`, `too-many-arguments-threshold = 7`. Never blanket-enable `restriction`/`nursery`.

## Check Workflow (before every commit)

```bash
cargo fmt --all -- --check
cargo check --all-targets --all-features
cargo clippy --all-targets --all-features -- -D warnings
cargo machete
cargo deny check
cargo nextest run --all-features
cargo test --doc --all-features   # nextest skips doc tests
```

## Error Handling

| Context | Library | Why |
|---------|---------|-----|
| Library | `thiserror` | Typed, matchable errors |
| App | `anyhow` | Context chains |
| CLI | `color-eyre` | Pretty terminal output |

- No `.unwrap()` in library code
- `.expect("invariant: reason")` only when guaranteed
- No `.unwrap()`/`.expect()` in async (panics poison runtime)
- Always `op().context("desc")?` in application code

## New Project Checklist

- `cargo new --bin`/`--lib`
- `.cargo/config.toml` with `target-dir` + sccache
- `rustfmt.toml`, `clippy.toml`, `[lints]` in `Cargo.toml`
- `cargo deny init` + customize `deny.toml`
- `.config/nextest.toml` with CI retry profile
- Workspaces: `resolver = "2"` explicit
- Commit `Cargo.lock` always

## Anti-Patterns

- No `.unwrap()` in library code
- No glob imports from `std::collections`
- Never ignore `#[must_use]` return values
- No `unsafe` without `// SAFETY:` comment
- No manual `Display` on errors when `thiserror` available
- `cargo nextest` over `cargo test` when available
- Never write build artifacts to bind-mounted source dir
- Never commit without `cargo fmt --all`
- Always commit `Cargo.lock`
