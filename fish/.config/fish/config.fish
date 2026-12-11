# User scripts and executables
fish_add_path --global "$HOME/.local/bin"

# Disable default Fish greeting
set -g fish_greeting ""

# Interactive session
if status is-interactive
    if command -q fastfetch
        fastfetch
    end
end
