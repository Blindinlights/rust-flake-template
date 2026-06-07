# rust-flake-template

A [cargo-generate](https://cargo-generate.github.io/cargo-generate/) template for Rust projects with [flake-parts](https://flake.parts/) Nix integration.

## Prerequisites

Install `cargo-generate`:

```sh
cargo install cargo-generate
```

For Nix flake support, install [Nix](https://nixos.org/download.html) with flakes enabled.

## Usage

Generate a new project from GitHub:

```sh
cargo generate --git https://github.com/<user>/rust-flake-template.git
```

Or test locally:

```sh
cargo generate --path .
```

You will be prompted for the following options:

| Option | Default | Description |
|---|---|---|
| `project_kind` | `bin` | `bin` (executable) or `lib` (library) |
| `use_flake` | `true` | Generate `flake.nix` and `nix/` modules |
| `use_treefmt` | `true` | Enable [treefmt-nix](https://github.com/numtide/treefmt-nix) for unified formatting |
| `use_just` | `true` | Generate a `justfile` with common commands |
| `use_direnv` | `true` | Generate `.envrc` for [direnv](https://direnv.net/) |
| `use_github_actions` | `false` | Generate GitHub Actions CI workflow |
| `use_rust_overlay` | `false` | Use [rust-overlay](https://github.com/oxalica/rust-overlay) instead of nixpkgs Rust |
| `use_nix_build` | `false` | Enable `packages.default` via `buildRustPackage` |

## After Generation

Format the generated Nix files (recommended):

```sh
nix fmt
```

### Enter the dev shell

```sh
cd <project-name>
nix develop
```

### Using direnv

If `use_direnv` is enabled, direnv will automatically load the dev shell when you enter the project directory:

```sh
direnv allow
```

### Common commands

With `just`:

```sh
just check    # cargo check
just test     # cargo test
just fmt      # cargo fmt + nix fmt
just clippy   # cargo clippy -- -D warnings
```

Without `just`:

```sh
cargo check
cargo test
cargo fmt
cargo clippy -- -D warnings
```

### Formatting

```sh
nix fmt         # requires use_treefmt
cargo fmt       # always available
```

### Nix flake check

```sh
nix flake check
```

### Nix build

`use_nix_build` is **disabled by default** because the primary goal is a working devShell. `nix build` requires a `Cargo.lock` file:

```sh
cargo generate-lockfile
nix build
```

## rust-overlay

When `use_rust_overlay` is enabled, the Rust toolchain comes from [oxalica/rust-overlay](https://github.com/oxalica/rust-overlay) (stable channel) with these extensions:

- `rust-src`
- `rustfmt`
- `clippy`
- `rust-analyzer`

When disabled, Rust tools come directly from nixpkgs.

## Project Structure

```text
.
├── Cargo.toml
├── flake.nix              # flake-parts entry point (devShell, checks, packages)
├── .envrc                 # direnv integration
├── justfile               # command runner
├── src/
│   ├── main.rs            # bin projects
│   └── lib.rs             # lib projects
├── nix/
│   └── modules/
│       └── treefmt.nix    # treefmt formatting config
└── .github/
    └── workflows/
        └── ci.yml         # GitHub Actions CI
```

## Local Testing

```sh
cargo generate --path .
cd <generated-project>
nix fmt
nix develop
cargo check
nix flake check
```
