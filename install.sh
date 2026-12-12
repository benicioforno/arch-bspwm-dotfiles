#!/usr/bin/env bash
set -euo pipefail

DOTFILES="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

OFFICIAL_PACKAGES=(
    base-devel git stow
    xorg-server xorg-xrandr xorg-xrdb xorg-xsetroot xorg-xprop
    bspwm sxhkd picom polybar lightdm lightdm-gtk-greeter polkit-gnome
    fish kitty rofi dunst thunar gvfs feh firefox flameshot
    networkmanager pipewire-alsa pipewire-pulse wireplumber pavucontrol
    brightnessctl ddcutil fastfetch btop
    neovim ripgrep fd lazygit tree-sitter-cli curl unzip xclip
    papirus-icon-theme breeze-cursors
    ttf-jetbrains-mono-nerd noto-fonts noto-fonts-emoji
)
AUR_PACKAGES=(otf-departure-mono-nerd)

MODULES=(
    bspwm sxhkd polybar picom fish kitty nvim rofi dunst
    gtk fontconfig thunar fastfetch btop xresources mimeapps themes icons wallpapers
    mangohud vkbasalt
)

confirm() {
    local answer
    read -rp "$1 [s/N]: " answer && [[ "$answer" =~ ^[sS]$ ]]
}

check_package_safety() {
    local ignored groups
    ignored="$(pacman-conf IgnorePkg)" || return 1
    groups="$(pacman-conf IgnoreGroup)" || return 1
    if [[ -n "$ignored" || -n "$groups" ]]; then
        printf 'Operação bloqueada por IgnorePkg ou IgnoreGroup.\n%s\n%s\n' \
            "$ignored" "$groups" >&2
        return 1
    fi
}

install_official() {
    check_package_safety || return 1
    printf '%s\n' 'O Pacman fará uma atualização completa e poderá atualizar kernels e drivers já instalados.'
    confirm "Autorizar a atualização completa e a instalação dos pacotes oficiais?" || return 1
    sudo pacman -Syu --needed "${OFFICIAL_PACKAGES[@]}"
}

install_aur() {
    local package build_root
    local -a missing=()
    for package in "${AUR_PACKAGES[@]}"; do
        pacman -Q "$package" >/dev/null 2>&1 || missing+=("$package")
    done
    if (( ${#missing[@]} == 0 )); then
        printf '%s\n' 'Os pacotes AUR essenciais já estão instalados.'
        return 0
    fi
    check_package_safety || return 1
    printf 'Pacotes AUR: %s\n' "${missing[*]}"
    confirm "Preparar a instalação destes pacotes AUR?" || return 1
    install_official || return 1

    build_root="$(mktemp -d)" || return 1
    printf 'Receitas e arquivos de compilação: %s\n' "$build_root"
    for package in "${missing[@]}"; do
        git clone "https://aur.archlinux.org/$package.git" "$build_root/$package" || return 1
        printf 'Revise o PKGBUILD em %s/%s/PKGBUILD.\n' "$build_root" "$package"
        confirm "Compilar e instalar $package?" || return 1
        check_package_safety || return 1
        (cd "$build_root/$package" && makepkg --syncdeps --install) || return 1
    done
}

# Use real directories as containers for links. Leave any existing linked
# directory alone; Stow will validate its ownership during the simulation.
has_linked_parent() {
    local parent="${1%/*}"
    [[ "$parent" != "$1" ]] || return 1
    while [[ "$parent" != "$HOME" ]]; do
        [[ -L "$parent" ]] && return 0
        parent="${parent%/*}"
    done
    return 1
}

restore_dotfiles() (
    command -v stow >/dev/null || { printf 'Instale GNU Stow primeiro.\n' >&2; return 1; }
    confirm "Fazer backup dos conflitos e aplicar os dotfiles em $HOME?" || return 1
    umask 077

    local backup='' files entry relative source target module
    local -a moved=() new_links=()
    local -a options=(
        --dir="$DOTFILES" --target="$HOME" --no-folding
        --ignore='(^|/)(profile|fish_variables|logs|[^/]*\.bak)$'
    )

    rollback() {
        local status=$? link path
        unlink -- "$files"
        for link in "${new_links[@]}"; do
            path="$HOME/${link#*/}"
            if [[ -L "$path" && "$(realpath -m -- "$path")" == "$(realpath -m -- "$DOTFILES/$link")" ]]; then
                unlink -- "$path" || printf 'Verifique o link %s.\n' "$path" >&2
            fi
        done
        if (("${#moved[@]}")); then
            for path in "${moved[@]}"; do
                if [[ ! -e "$HOME/$path" && ! -L "$HOME/$path" ]]; then
                    mv -- "$backup/$path" "$HOME/$path" || printf 'Restaure %s manualmente.\n' "$path" >&2
                else
                    printf 'Conflito ao recuperar %s.\n' "$path" >&2
                fi
            done
        fi
        [[ -z "$backup" ]] || printf 'Verifique o backup em %s.\n' "$backup" >&2
        return "$status"
    }

    # Include new, non-ignored files while this checkout is under development.
    files="$(mktemp)" || return 1
    trap rollback EXIT
    trap 'exit 130' INT
    trap 'exit 143' TERM
    git -C "$DOTFILES" ls-files -z --cached --others --exclude-standard -- "${MODULES[@]}" >"$files" || return 1
    while IFS= read -r -d '' entry; do
        relative="${entry#*/}"
        case "/$relative" in
            */.gitignore|*/.gitmodules|*/.git/*|*/profile|*/fish_variables|*/logs/*|*.bak|/README*|/LICENSE*|/COPYING*) continue ;;
        esac
        source="$DOTFILES/$entry"
        target="$HOME/$relative"
        [[ -f "$source" || -L "$source" ]] || continue
        has_linked_parent "$target" && continue
        [[ ! -L "$target" ]] || continue
        if [[ -f "$target" ]]; then
            if [[ -z "$backup" ]]; then
                backup="$(mktemp -d "$HOME/.dotfiles-backup.XXXXXXXX")" || return 1
            fi
            mkdir -p -- "$(dirname -- "$backup/$relative")" || return 1
            mv -- "$target" "$backup/$relative" || return 1
            moved+=("$relative")
        fi
        [[ ! -e "$target" ]] || continue
        new_links+=("$entry")
    done <"$files"

    stow "${options[@]}" --simulate --verbose "${MODULES[@]}" || return 1
    stow "${options[@]}" --verbose "${MODULES[@]}" || return 1
    trap - EXIT
    unlink -- "$files"
    [[ -z "$backup" ]] || printf 'Backup disponível em %s.\n' "$backup"
    printf '%s\n' 'Dotfiles aplicados.'
)

select_profile() {
    local choice profile
    read -rp 'Perfil [1 Genérico, 2 Dell G15, Enter para manter]: ' choice || return 1
    case "$choice" in
        1) profile=default ;;
        2) profile=dell-g15 ;;
        '') return 0 ;;
        *) printf 'Perfil inválido.\n' >&2; return 1 ;;
    esac
    local path="$HOME/.config/bspwm/profile"
    [[ -d "${path%/*}" && ! -L "$path" ]] || return 1
    printf '%s\n' "$profile" >"$path"
}

install_slidefx() {
    if ! command -v git >/dev/null || ! command -v make >/dev/null; then
        printf 'Instale git e base-devel pela opção de pacotes oficiais.\n' >&2
        return 1
    fi
    confirm "Instalar o bspwm-slidefx em ~/.local/bin?" || return 1
    bash "$DOTFILES/install-slidefx.sh"
}

main() {
    if (( EUID == 0 )) || [[ ! -f /etc/arch-release ]]; then
        printf 'Execute em um Arch Linux como usuário comum.\n' >&2
        return 1
    fi

    local choice
    while true; do
        printf '\n%s\n' 'Arch Linux · BSPWM dotfiles' \
            '1) Instalar pacotes oficiais' \
            '2) Instalar dependências AUR' \
            '3) Aplicar dotfiles com GNU Stow' \
            '4) Selecionar perfil de hardware' \
            '5) Instalar bspwm-slidefx' \
            '0) Sair'
        read -rp 'Escolha: ' choice || return 0
        case "$choice" in
            1) install_official ;;
            2) install_aur ;;
            3) restore_dotfiles ;;
            4) select_profile ;;
            5) install_slidefx ;;
            0) return 0 ;;
            *) printf 'Opção inválida.\n'; continue ;;
        esac || printf 'Operação interrompida ou não concluída.\n' >&2
    done
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    main
fi
