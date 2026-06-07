{
  description = "{{crate_name}}";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    {%- if use_treefmt %}
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    {%- endif %}
    {%- if use_rust_overlay %}
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    {%- endif %}
  };

  outputs = inputs:
    inputs.flake-parts.lib.mkFlake {inherit inputs;} {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];

      imports = [
        {%- if use_treefmt %}
        inputs.treefmt-nix.flakeModule
        ./nix/modules/treefmt.nix
        {%- endif %}
      ];

      perSystem = {pkgs, ...}: let
        rustToolchain =
          {%- if use_rust_overlay %}
          let
            overlay = inputs.rust-overlay.overlays.default;
            overlayedPkgs = import pkgs.path {
              inherit (pkgs) system;
              overlays = [overlay];
            };
          in
            overlayedPkgs.rust-bin.stable.latest.default.override {
              extensions = ["rust-src" "rustfmt" "clippy" "rust-analyzer"];
            };
          {%- else %}
          pkgs.rustc;
          {%- endif %}
      in {
        devShells.default = pkgs.mkShell {
          packages =
            [
              rustToolchain
              {%- unless use_rust_overlay %}
              pkgs.cargo
              pkgs.rustfmt
              pkgs.clippy
              pkgs.rust-analyzer
              {%- endunless %}
              pkgs.pkg-config
              pkgs.openssl
              pkgs.git
              {%- if use_just %}
              pkgs.just
              {%- endif %}
            ];

          env = {
            RUST_BACKTRACE = "1";
          };

          shellHook = ''
            echo "Entering devShell for {{crate_name}}"
          '';
        };

        checks =
          {%- if use_treefmt %}
          {};
          {%- else %}
          {
            cargo-fmt = pkgs.runCommand "cargo-fmt-check" {
              nativeBuildInputs = [pkgs.rustfmt pkgs.cargo];
            } ''
              cp -r ${inputs.self} src
              chmod -R u+w src
              cd src
              export HOME=$TMPDIR
              cargo fmt --check --manifest-path Cargo.toml
              touch $out
            '';
          };
          {%- endif %}

        {%- if use_nix_build %}

        packages.default = let
          cargoLock = ./Cargo.lock;
        in
          if builtins.pathExists cargoLock
          then
            pkgs.rustPlatform.buildRustPackage {
              pname = "{{crate_name}}";
              version = "0.1.0";
              src = inputs.self;
              cargoLock.lockFile = cargoLock;
            }
          else throw "Cargo.lock not found. Run 'cargo generate-lockfile' first.";
        {%- endif %}
      };
    };
}
