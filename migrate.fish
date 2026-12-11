#!/usr/bin/env fish

set dotfiles "$HOME/.dotfiles"

function migrate
    set -l package $argv[1]
    set -l relative $argv[2]
    set -l source "$HOME/$relative"
    set -l target "$dotfiles/$package/$relative"

    if test -L "$source"
        echo "[LINK EXISTENTE] $source"
        return 0
    end

    if not test -e "$source"
        echo "[NÃO ENCONTRADO] $source"
        return 0
    end

    if test -e "$target"; or test -L "$target"
        echo "[CONFLITO] $target"
        return 1
    end

    mkdir -p (dirname "$target"); or return 1

    mv "$source" "$target"; or return 1

    if stow -n -v -d "$dotfiles" -t "$HOME" "$package"
        if stow -v -d "$dotfiles" -t "$HOME" "$package"
            echo "[OK] $package"
            return 0
        end
    end

    echo "[ERRO] Verifique $source e $target"
    if not test -e "$source"; and not test -L "$source"
        mv "$target" "$source"
    end

    return 1
end

migrate bspwm .config/bspwm
migrate sxhkd .config/sxhkd
migrate polybar .config/polybar
migrate picom .config/picom
migrate fish .config/fish
migrate kitty .config/kitty
migrate nvim .config/nvim
migrate rofi .config/rofi
migrate dunst .config/dunst
migrate mangohud .config/MangoHud
migrate gtk .config/gtk-3.0
migrate thunar .config/Thunar
migrate flameshot .config/flameshot
migrate openrgb .config/OpenRGB
migrate fastfetch .config/fastfetch
migrate btop .config/btop
migrate ranger .config/ranger
migrate mpv .config/mpv
migrate vkbasalt .config/vkBasalt
migrate autostart .config/autostart
migrate xresources .Xresources
migrate mimeapps .config/mimeapps.list

echo ""
echo "Migração finalizada. Confira os resultados acima."
