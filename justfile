default:
    just --list
{% if use_flake %}
dev:
    nix develop
{% endif %}
check:
    cargo check

test:
    cargo test
{% if use_flake %}
fmt:
    cargo fmt
    nix fmt
{% else %}
fmt:
    cargo fmt
{% endif %}
clippy:
    cargo clippy -- -D warnings
