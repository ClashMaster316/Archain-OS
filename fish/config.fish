# Archains Fish configuration

set -g fish_greeting ""

# User-local executable directories
fish_add_path "$HOME/.local/bin"
fish_add_path "$HOME/.cargo/bin"

# Starship prompt
starship init fish | source
