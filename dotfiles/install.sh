#!/bin/bash
# install.sh - Centralized installer for dotfiles
cd "$(dirname "$0")" || exit

# 1. Run user installation
sh user/install.sh

# 2. Run system installation
sh system/install.sh

# 3. Build and install custom tools
if command -v cargo >/dev/null 2>&1; then
    echo "Building and installing agy-statusline..."
    cargo build --release --locked --manifest-path ../tools/agy-statusline/Cargo.toml
    install -Dm755 ../tools/agy-statusline/target/release/agy-statusline ~/.local/bin/agy-statusline
else
    echo "Skipping agy-statusline (cargo not installed)"
fi

echo ""
echo "Finish"
