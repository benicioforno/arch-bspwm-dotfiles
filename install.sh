#!/usr/bin/env bash

set -euo pipefail

# Directories
DOTFILES="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PACKAGES="$DOTFILES/packages"
BACKUP="$HOME/.dotfiles-backups/$(date +%Y-%m-%d_%H-%M-%S)"

# Default hardware profile
PROFILE="default"

# Colors
GREEN='\033[1;32m'
RED='\033[1;31m'
YELLOW='\033[1;33m'
MAUVE='\033[1;35m'
BLUE='\033[1;34m'
RESET='\033[0m'

# Stow modules
MODULES=(
    bspwm
    sxhkd
    polybar
    picom
    fish
    kitty
    nvim
    rofi
    dunst
    mangohud
    gtk
    thunar
    fastfetch
    btop
    vkbasalt
    xresources
    mimeapps
    themes
    icons
    wallpapers
)

# Messages
info() {
    printf "${BLUE}[INFO]${RESET} %s\n" "$*"
}

success() {
    printf "${GREEN}[OK]${RESET} %s\n" "$*"
}

warn() {
    printf "${YELLOW}[AVISO]${RESET} %s\n" "$*"
}

error() {
    printf "${RED}[ERRO]${RESET} %s\n" "$*" >&2
}

# Confirmation
confirm() {
    local answer
    read -rp "$1 [s/N]: " answer
    [[ "$answer" =~ ^[sS]$ ]]
}

# Read package names, ignoring inline comments and blank lines.
read_package_list() {
    local -n result=$1
    shift
    local file line package

    result=()
    for file in "$@"; do
        while IFS= read -r line || [[ -n "$line" ]]; do
            read -r package <<< "${line%%//*}"
            if [[ -n "$package" ]]; then
                result+=("$package")
            fi
        done < "$file" || return 1
    done
}

# Environment validation
check_environment() {
    if [[ "$EUID" -eq 0 ]]; then
        error "Não execute o instalador como root."
        exit 1
    fi

    if [[ ! -f /etc/arch-release ]]; then
        error "Este instalador é destinado ao Arch Linux."
        exit 1
    fi

    if [[ ! -d "$PACKAGES" ]]; then
        error "Diretório de pacotes não encontrado."
        exit 1
    fi

    success "Ambiente validado."
}

# Package manager safety check
check_package_safety() {
    local ignored
    local ignored_groups

    ignored="$(pacman-conf IgnorePkg)" || return 1
    ignored_groups="$(pacman-conf IgnoreGroup)" || return 1

    if [[ -n "$ignored" || -n "$ignored_groups" ]]; then
        warn "Existem pacotes ou grupos bloqueados."

        printf '%s\n' "$ignored" "$ignored_groups"

        warn "Instalação automática bloqueada por segurança."
        warn "Revise a compatibilidade dos pacotes manualmente."

        return 1
    fi

    return 0
}

# Official packages
install_pacman() {
    check_package_safety || return 1
    info "Instalação dos pacotes oficiais."

    local -a packages
    local ignored

    ignored="$(pacman-conf IgnorePkg)" || return 1

    if [[ -n "$ignored" ]]; then
        warn "Existem pacotes bloqueados pelo IgnorePkg:"
        printf '%s\n' "$ignored"
        warn "Atualização automática interrompida."
        warn "Revise a compatibilidade dos pacotes manualmente."
        return 1
    fi

    if ! confirm "Atualizar o sistema e instalar os pacotes oficiais?"; then
        return 1
    fi

    read_package_list packages "$PACKAGES/pacman.txt" || return 1

    sudo pacman -Syu --needed "${packages[@]}" || return 1

    success "Pacotes oficiais instalados."
}

# AUR helper
install_paru() {
    check_package_safety || return 1
    if command -v paru >/dev/null 2>&1; then
        success "Paru já está instalado."
        return 0
    fi

    info "Instalando Paru."

    sudo pacman -S --needed base-devel git || return 1

    local build_dir
    build_dir="$(mktemp -d)" || return 1

    if ! (
        git clone https://aur.archlinux.org/paru.git "$build_dir/paru" &&
            cd "$build_dir/paru" &&
            makepkg -si
    ); then
        error "Falha na instalação do Paru."
        warn "Arquivos de compilação preservados em: $build_dir"
        return 1
    fi

    rm -rf -- "$build_dir" || return 1

    success "Paru instalado."
}

# AUR packages
install_aur() {
    check_package_safety || return 1
    info "Instalação dos pacotes AUR."

    local -a packages
    local ignored

    ignored="$(pacman-conf IgnorePkg)" || return 1

    if [[ -n "$ignored" ]]; then
        warn "Existem pacotes bloqueados pelo IgnorePkg."
        warn "Instalação automática do AUR interrompida."
        return 1
    fi

    if ! confirm "Atualizar o sistema e instalar os pacotes AUR?"; then
        return 1
    fi

    sudo pacman -Syu || return 1

    install_paru || return 1

    read_package_list packages "$PACKAGES/aur.txt" || return 1

    paru -S --needed "${packages[@]}" || return 1

    success "Pacotes AUR instalados."
}

# Hardware profile selection
select_profile() {
    echo
    info "Selecione o perfil de hardware:"
    echo
    echo "1) Genérico"
    echo "2) Dell G15 5530"
    echo

    local choice
    read -rp "Escolha [1-2]: " choice

    case "$choice" in
    2)
        PROFILE="dell-g15"
        ;;
    *)
        PROFILE="default"
        ;;
    esac

    success "Perfil selecionado: $PROFILE"
}

# Hardware information
detect_hardware() {
    info "Hardware detectado:"

    if command -v lscpu >/dev/null 2>&1; then
        LC_ALL=C lscpu | grep -E '^Vendor ID:|^Model name:' || true
    fi

    if command -v lspci >/dev/null 2>&1; then
        lspci | grep -Ei 'VGA|3D|Display' || true
    fi
}

# Hardware packages
install_hardware() {
    check_package_safety || return 1
    info "Perfil de hardware: $PROFILE"

    if [[ "$PROFILE" == "dell-g15" ]]; then
        if confirm "Instalar os pacotes específicos do Dell G15?"; then
            local -a packages

            read_package_list packages "$PACKAGES/hardware/intel.txt" \
                "$PACKAGES/hardware/dell-g15.txt" || return 1

            sudo pacman -Syu --needed "${packages[@]}" || return 1

            success "Pacotes do Dell G15 instalados."
        fi
    else
        info "Perfil genérico: nenhum pacote específico obrigatório."
    fi
}

# Restore dotfiles with GNU Stow
restore_dotfiles() {
    info "Restaurando configurações com GNU Stow."

    if ! command -v stow >/dev/null 2>&1; then
        error "GNU Stow não está instalado."
        return 1
    fi

    local -a options=(
        --dir="$DOTFILES"
        --target="$HOME"
        --ignore='(^|/)[^/]*\.bak$'
        --ignore='(^|/)fish_variables$'
        --ignore='(^|/)profile$'
    )

    info "Simulando a aplicação dos módulos."

    if ! stow "${options[@]}" --simulate --verbose "${MODULES[@]}"; then
        error "Conflitos encontrados durante a simulação."
        return 1
    fi

    info "Aplicando os módulos."

    if ! stow "${options[@]}" --verbose "${MODULES[@]}"; then
        error "Falha durante a aplicação dos dotfiles."
        return 1
    fi

    success "Dotfiles restaurados."
}

# Backup existing configuration
backup_config() {
    local relative="$1"
    local source="$HOME/$relative"
    local destination="$BACKUP/$relative"

    if [[ ! -e "$source" && ! -L "$source" ]]; then
        return 0
    fi

    if [[ -L "$source" ]]; then
        info "Link simbólico preservado: $relative"
        return 0
    fi

    if [[ -e "$destination" || -L "$destination" ]]; then
        error "Já existe um backup de: $relative"
        return 1
    fi

    mkdir -p "$(dirname "$destination")" || return 1

    cp -a -- "$source" "$destination" || return 1

    success "Backup realizado: $relative"
}

# Backup existing dotfiles
backup_existing_configs() {
    local -a paths=(
        .config/bspwm
        .config/sxhkd
        .config/polybar
        .config/picom
        .config/fish
        .config/kitty
        .config/nvim
        .config/rofi
        .config/dunst
        .config/MangoHud
        .config/gtk-3.0
        .config/Thunar
        .config/fastfetch
        .config/btop
        .config/vkBasalt
        .config/mimeapps.list
        .Xresources
    )

    local path

    for path in "${paths[@]}"; do
        backup_config "$path" || return 1
    done
}

# Apply selected hardware profile
apply_profile() {
    local profile_file="$HOME/.config/bspwm/profile"

    if [[ ! -d "$HOME/.config/bspwm" ]]; then
        error "Restaure o BSPWM antes de aplicar o perfil."
        return 1
    fi

    printf '%s\n' "$PROFILE" >"$profile_file" || return 1

    success "Perfil aplicado: $PROFILE"
}

# Complete dotfiles restoration
setup_dotfiles() {
    info "Preparando a restauração dos dotfiles."

    if [[ "${1:-}" != "--keep-profile" ]]; then
        detect_hardware
        select_profile || return 1
    fi

    if ! confirm "Iniciar backup e restauração das configurações?"; then
        return 1
    fi

    umask 077

    BACKUP="$(mktemp -d "$HOME/.dotfiles-backup.XXXXXXXX")" || return 1

    info "Diretório de backup: $BACKUP"

    backup_existing_configs || return 1

    if ! prepare_existing_configs; then
        rollback_configs
        return 1
    fi

    if ! restore_dotfiles; then
        rollback_configs
        return 1
    fi

    if ! apply_profile; then
        error "Não foi possível aplicar o perfil."
        warn "Backup preservado em: $BACKUP"
        return 1
    fi

    success "Configurações restauradas com sucesso."
    info "Backup disponível em: $BACKUP"
}

# Install BSPWM SlideFX
install_slidefx() {
    check_package_safety || return 1
    info "Instalação do bspwm-slidefx."

    if ! confirm "Instalar o bspwm-slidefx?"; then
        return 1
    fi

    if [[ ! -f "$DOTFILES/install-slidefx.sh" ]]; then
        error "Instalador do bspwm-slidefx não encontrado."
        return 1
    fi

    sudo pacman -S --needed git make || return 1

    bash "$DOTFILES/install-slidefx.sh" || return 1

    success "bspwm-slidefx instalado."
}

# Configure systemd services
configure_services() {
    info "Configuração dos serviços systemd."

    local -a services=(
        NetworkManager.service
        lightdm.service
        bluetooth.service
        power-profiles-daemon.service
        ufw.service
        systemd-timesyncd.service
        fstrim.timer
    )

    local service
    local state

    for service in "${services[@]}"; do
        state="$(systemctl is-enabled "$service" 2>/dev/null || true)"

        case "$state" in
        enabled)
            success "Já habilitado: $service"
            ;;
        disabled)
            if confirm "Habilitar $service?"; then
                sudo systemctl enable "$service" || return 1
                success "Habilitado: $service"
            fi
            ;;
        *)
            warn "Serviço ignorado: $service ($state)"
            ;;
        esac
    done

    success "Configuração dos serviços concluída."
}

# NVIDIA driver information
configure_nvidia() {
    info "Verificando hardware NVIDIA."

    if ! command -v lspci >/dev/null 2>&1; then
        warn "lspci não está disponível."
        return 1
    fi

    if ! lspci -nn | grep -Ei 'VGA|3D|Display' | grep -qi NVIDIA; then
        info "Nenhuma GPU NVIDIA detectada."
        return 0
    fi

    success "GPU NVIDIA detectada."

    lspci | grep -Ei 'VGA|3D|Display' | grep -i NVIDIA

    echo
    info "Pacotes NVIDIA instalados:"

    pacman -Q | grep -i nvidia || true

    echo
    info "Kernel atual:"

    uname -r

    echo
    info "PKGBUILD personalizado disponível em:"

    echo "$PACKAGES/custom/nvidia-580xx-open-dkms/PKGBUILD"

    warn "A instalação do driver NVIDIA deve ser realizada manualmente."
    warn "Verifique a compatibilidade entre driver, bibliotecas e kernels."
}

# Execute menu action safely
run_action() {
    if "$@"; then
        return 0
    else
        warn "Operação interrompida ou não concluída."
        return 0
    fi
}

# Complete installation
install_all() {
    info "Instalação completa do ambiente Arch BSPWM."

    check_package_safety || return 1

    detect_hardware
    select_profile || return 1

    if ! confirm "Iniciar a instalação completa?"; then
        return 1
    fi

    install_pacman || return 1

    install_hardware || return 1

    install_aur || return 1

    install_slidefx || return 1

    setup_dotfiles --keep-profile || return 1

    configure_services || return 1

    configure_nvidia || return 1

    success "Processo de instalação concluído."

    warn "Revise manualmente os drivers e as configurações do sistema."

    info "Backup: $BACKUP"
}

# Optional system packages
install_system() {
    check_package_safety || return 1

    info "Instalação dos componentes do sistema."

    local -a packages

    read_package_list packages "$PACKAGES/system.txt" || return 1

    printf '%s\n' "${packages[@]}"

    warn "Esta operação inclui kernels, headers e firmware."

    if ! confirm "Instalar os componentes do sistema?"; then
        return 1
    fi

    sudo pacman -Syu --needed "${packages[@]}" || return 1

    success "Componentes do sistema instalados."
}

# Interactive menu
show_menu() {
    while true; do
        echo
        printf "${MAUVE}"
        echo "=========================================="
        echo "       ARCH BSPWM DOTFILES INSTALLER"
        echo "=========================================="
        printf "${RESET}"
        echo
        echo "1) Instalar pacotes oficiais"
        echo "2) Instalar Paru e pacotes AUR"
        echo "3) Configurar perfil de hardware"
        echo "4) Restaurar dotfiles com GNU Stow"
        echo "5) Instalar bspwm-slidefx"
        echo "6) Configurar serviços systemd"
        echo "7) Verificar drivers NVIDIA"
        echo "8) Instalação completa"
        echo "9) Instalar componentes do sistema"
        echo
        echo "0) Sair"
        echo

        local choice
        read -rp "Escolha uma opção: " choice || return 0

        case "$choice" in
        1) run_action install_pacman ;;
        2) run_action install_aur ;;
        3)
            detect_hardware
            if select_profile; then
                run_action install_hardware
            fi
            ;;
        4) run_action setup_dotfiles ;;
        5) run_action install_slidefx ;;
        6) run_action configure_services ;;
        7) run_action configure_nvidia ;;
        8) run_action install_all ;;
        9) run_action install_system ;;
        0)
            success "Instalador encerrado."
            return 0
            ;;
        *) warn "Opção inválida." ;;
        esac

        echo
        read -rp "Pressione Enter para continuar..."
    done
}

# Move previously backed-up configurations
prepare_config() {
    local relative="$1"
    local source="$HOME/$relative"
    local backup="$BACKUP/$relative"
    local destination="$BACKUP/originals/$relative"

    if [[ -L "$source" ]]; then
        info "Link simbólico preservado: $relative"
        return 0
    fi

    if [[ ! -e "$source" ]]; then
        return 0
    fi

    if [[ ! -e "$backup" ]]; then
        error "Backup não encontrado: $relative"
        return 1
    fi

    if [[ -e "$destination" || -L "$destination" ]]; then
        error "Destino já existente: $destination"
        return 1
    fi

    mkdir -p "$(dirname "$destination")" || return 1

    mv -n -- "$source" "$destination" || return 1

    if [[ -e "$source" || -L "$source" ]]; then
        error "Não foi possível mover: $relative"
        return 1
    fi

    success "Configuração original preservada: $relative"
}

# Restore original configurations after failure
rollback_configs() {
    warn "Iniciando recuperação das configurações originais."

    local original_dir="$BACKUP/originals"
    local original relative destination
    local failed=0

    if [[ ! -d "$original_dir" ]]; then
        info "Nenhuma configuração original foi movida."
        return 0
    fi

    local -a paths=(
        .config/bspwm
        .config/sxhkd
        .config/polybar
        .config/picom
        .config/fish
        .config/kitty
        .config/nvim
        .config/rofi
        .config/dunst
        .config/MangoHud
        .config/gtk-3.0
        .config/Thunar
        .config/fastfetch
        .config/btop
        .config/vkBasalt
        .config/mimeapps.list
        .Xresources
    )

    for relative in "${paths[@]}"; do
        original="$original_dir/$relative"
        destination="$HOME/$relative"

        if [[ ! -e "$original" && ! -L "$original" ]]; then
            continue
        fi

        if [[ -e "$destination" || -L "$destination" ]]; then
            warn "Conflito durante a recuperação: $relative"
            failed=1
            continue
        fi

        if mkdir -p "$(dirname "$destination")" &&
            mv -n -- "$original" "$destination" &&
            [[ ! -e "$original" && ! -L "$original" ]]; then

            success "Configuração recuperada: $relative"
        else
            error "Falha ao recuperar: $relative"
            failed=1
        fi
    done

    if [[ "$failed" -ne 0 ]]; then
        warn "Recuperação incompleta."
        warn "Arquivos preservados em: $BACKUP"
        return 1
    fi

    success "Recuperação concluída."
}

# Prepare existing configurations
prepare_existing_configs() {
    local -a paths=(
        .config/bspwm
        .config/sxhkd
        .config/polybar
        .config/picom
        .config/fish
        .config/kitty
        .config/nvim
        .config/rofi
        .config/dunst
        .config/MangoHud
        .config/gtk-3.0
        .config/Thunar
        .config/fastfetch
        .config/btop
        .config/vkBasalt
        .config/mimeapps.list
        .Xresources
    )

    local path

    for path in "${paths[@]}"; do
        prepare_config "$path" || return 1
    done
}

# Main
check_environment

info "Dotfiles: $DOTFILES"
info "Backup: $BACKUP"
info "Módulos disponíveis: ${#MODULES[@]}"

show_menu
