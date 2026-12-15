# Dotfiles para Arch Linux com BSPWM

Configurações do meu ambiente BSPWM, versionadas com Git e vinculadas ao diretório pessoal pelo GNU Stow. O repositório pressupõe um Arch Linux funcional com usuário comum, rede e vídeo configurados. O instalador aplica os dotfiles e instala as dependências da sessão gráfica.

## Capturas de tela

![Área de trabalho com BSPWM, Polybar e o tema monocromático](assets/prints-of-the-system/departure-dark-desktop.png)

![Launcher Rofi em tons de cinza com Departure Mono](assets/prints-of-the-system/departure-dark-rofi.png)

![Terminal Kitty com Fastfetch e btop no tema monocromático](assets/prints-of-the-system/departure-dark-fastfetch-btop.png)

## Estrutura

| Caminho | Conteúdo |
|---|---|
| `install.sh` e `install-slidefx.sh` | Menu de instalação e instalador da versão fixada do bspwm-slidefx |
| `bspwm/`, `sxhkd/`, `polybar/`, `picom/` | Sessão X11, atalhos, barra e compositor |
| `fish/`, `kitty/`, `nvim/`, `rofi/`, `dunst/` | Shell, terminal, LazyVim, launcher e notificações |
| `gtk/`, `fontconfig/`, `xresources/`, `thunar/`, `mimeapps/` | Preferências do usuário, tipografia e associações |
| `themes/`, `icons/`, `wallpapers/`, `assets/` | Temas, ícones, wallpapers e capturas do README |
| `fastfetch/`, `btop/`, `mangohud/`, `vkbasalt/` | Monitoramento e preferências de overlays |
| `system/` | Referências específicas da máquina, incluindo a receita NVIDIA arquivada |

## Instalação

Em um Arch Linux novo, instale o Git com uma atualização completa e clone o repositório:

```bash
sudo pacman -Syu --needed git
git clone https://github.com/benicioforno/arch-bspwm-dotfiles.git ~/.dotfiles
cd ~/.dotfiles
./install.sh
```

Execute o instalador como usuário comum. Use as opções abaixo. As opções de pacotes pedem confirmação antes de uma atualização completa do Arch, que pode incluir novas versões de kernels e drivers já instalados. Se houver entradas em `IgnorePkg` ou `IgnoreGroup`, as operações de pacotes são bloqueadas. Revise a compatibilidade das atualizações antes de prosseguir.

| Opção | Ação |
|---|---|
| 1 | Instala os pacotes oficiais usando `pacman -Syu --needed` |
| 2 | Para dependências AUR ausentes, prepara os pacotes oficiais, clona as receitas e pede confirmação após a revisão do PKGBUILD. Usa `makepkg` como usuário comum |
| 3 | Faz backup de arquivos conflitantes, simula e aplica os módulos pelo GNU Stow |
| 4 | Seleciona o perfil de hardware após aplicar os dotfiles. Enter mantém a seleção existente |
| 5 | Instala a ferramenta bspwm-slidefx em `~/.local/bin` para uso direto no terminal |
| 0 | Sai do instalador |

Em uma máquina nova, habilite manualmente o LightDM se ele for o gerenciador de login escolhido. Se usar o NetworkManager, habilite seu serviço e configure a conexão. Selecione a sessão BSPWM no login. Para usar o Fish como shell de login, rode `chsh -s /usr/bin/fish` e entre novamente. O PipeWire e o WirePlumber fornecem o áudio da sessão.

O perfil genérico detecta os monitores. O perfil Dell G15 5530 aplica o ajuste do monitor externo quando disponível. A seleção fica em `~/.config/bspwm/profile`. A Polybar detecta os sensores, bateria, controles de brilho DDC/CI e a presença de `nvidia-smi`.

## Dependências essenciais

O instalador declara as listas em `OFFICIAL_PACKAGES` e `AUR_PACKAGES` no `install.sh`.

| Uso | Pacotes oficiais |
|---|---|
| Instalação e compilação | `base-devel`, `git`, `stow` |
| Sessão gráfica | `xorg-server`, `xorg-xrandr`, `xorg-xrdb`, `xorg-xsetroot`, `xorg-xprop`, `bspwm`, `sxhkd`, `picom`, `polybar`, `lightdm`, `lightdm-gtk-greeter`, `polkit-gnome` |
| Sessão e atalhos | `fish`, `kitty`, `rofi`, `dunst`, `thunar`, `gvfs`, `feh`, `firefox`, `flameshot` |
| Rede, áudio e monitoramento | `networkmanager`, `pipewire-alsa`, `pipewire-pulse`, `wireplumber`, `pavucontrol`, `brightnessctl`, `ddcutil`, `fastfetch`, `btop` |
| LazyVim, busca e clipboard X11 | `neovim`, `ripgrep`, `fd`, `lazygit`, `tree-sitter-cli`, `curl`, `unzip`, `xclip` |
| Aparência e fontes de fallback | `papirus-icon-theme`, `breeze-cursors`, `ttf-jetbrains-mono-nerd`, `noto-fonts`, `noto-fonts-emoji` |

**AUR** — `otf-departure-mono-nerd` fornece a fonte principal. MangoHud, vkBasalt e o CLI usado pelo plugin opcional do Codex no Neovim podem ser instalados conforme o uso. Para DDC/CI, o monitor deve oferecer suporte a esse protocolo e o usuário precisa ter acesso ao dispositivo correspondente.

## Departure Mono

A família `DepartureMono Nerd Font Mono` fornece texto monoespaçado e os glifos Nerd Font usados na Polybar e no LazyVim. Kitty usa 10,5 pt para aproximar a largura das células da configuração anterior. O LazyVim herda a fonte do terminal. Polybar tem uma segunda fonte explícita para glifos ausentes.

As configurações do GTK 2, 3 e 4 também abrangem Thunar e outros aplicativos GTK. Fontconfig define Departure Mono para as famílias genéricas `sans-serif` e `monospace`, incluindo os aplicativos Qt que as consultam. Preferências explícitas de um aplicativo podem prevalecer. O Xresources define a fonte para URxvt. A cadeia de fallback usa JetBrains Mono Nerd Font, fontes de texto Unicode e Noto Color Emoji. As configurações do MangoHud mantêm suas próprias opções de tamanho.

```bash
fc-match 'DepartureMono Nerd Font Mono'
fc-match sans-serif
fc-match monospace
fc-match emoji
```

Para aplicar alterações em uma sessão X11 existente, mescle o Xresources com `xrdb -merge ~/.Xresources`, recarregue o Kitty com `Ctrl+Shift+F5` e o Dunst com `dunstctl reload`. O script `~/.config/polybar/launch.sh` reinicia só a barra. Reabra aplicativos GTK e Qt se eles mantiverem a fonte antiga em memória.

## Tema monocromático

BSPWM, Polybar, Rofi, Dunst e Kitty usam fundos escuros, texto principal branco e indicadores secundários em cinza. O GTK usa Adwaita escuro com realces neutros, o LazyVim usa o tema `quiet` com o Explorer e a Lualine ajustados, e o btop usa uma variação de `greyscale` com texto branco. Os ícones Papirus, o cursor Breeze Light e a fonte Departure Mono continuam em uso.

## Fastfetch

O Fastfetch usa o logo branco de `fastfetch/.config/fastfetch/arch-logo.txt`. A configuração encurta os nomes da CPU e da GPU NVIDIA deste notebook, oculta a GPU integrada e exibe a carga e o estado da alimentação da bateria.

## Polybar e espaçamento

A barra tem 25 px de altura e usa Departure Mono a 10 pt, com deslocamento vertical de 2 px. Em `polybar/.config/polybar/config.ini`, `module-margin = 3px` controla a margem de cada lado dos módulos, inclusive entre o ícone do Arch e os desktops. Os quatro valores `label-*-padding = 1` controlam o espaço em torno dos números dos desktops. O BSPWM usa 4 px de espaço entre janelas e carrega o wallpaper `dark-pixel-earth.png`.

Depois de editar a barra, rode `polybar-msg cmd restart`. Se o espaço abaixo dela parecer maior após mudar a altura, confira o valor reservado no monitor ativo com `bspc config -m focused top_padding`. Se o valor ainda refletir a altura anterior, ajuste-o para a altura atual com `bspc config -m focused top_padding 25`.

## Atalhos de janelas

| Atalho | Ação |
|---|---|
| `Super + Shift + H/J/K/L` | Troca a janela focada com a vizinha à esquerda, abaixo, acima ou à direita |
| `Super + Shift + M` | Alterna a orientação da divisão focada. O próximo toque restaura a orientação e a ordem anteriores |
| `Super + número` | Troca de desktop com a animação do bspwm-slidefx |
| `Super + [ / ]` | Vai ao desktop anterior ou seguinte com a mesma animação |
| `Super + Tab` | Volta ao último desktop visitado com animação |
| `Super + Shift + número` | Envia a janela ao desktop escolhido, acompanha a troca animada e mantém o foco nela |
| `Super + Esc` | Recarrega os atalhos do SXHKD |

Os atalhos e os desktops clicáveis da Polybar usam um script comum para sinalizar ao Picom a direção antes da troca. Ao ir para qualquer desktop de índice maior, as janelas do destino entram pela direita. Ao ir para um de índice menor, entram pela esquerda. Isso também vale para saltos entre desktops não adjacentes, mesmo ao mover uma janela junto. Sem o Picom, a troca mantém o foco e ocorre sem animação.

## GNU Stow e backup

Edite arquivos vinculados na cópia do repositório. Simule antes de aplicar um módulo individualmente:

```bash
cd ~/.dotfiles
stow --no-folding -nv -t "$HOME" kitty
stow --no-folding -v -t "$HOME" kitty
```

A opção 3 do instalador move arquivos regulares conflitantes para um diretório privado `~/.dotfiles-backup.XXXXXXXX/` e mantém a estrutura relativa ao HOME. Links existentes são preservados. A simulação detecta conflitos remanescentes e, em caso de falha, o instalador tenta recuperar os arquivos movidos. Mantenha o backup até validar a sessão.

Para recuperar uma configuração manualmente, execute `stow -D -t "$HOME" <módulo>` usando o nome do módulo correspondente e recoloque os arquivos do backup nos caminhos originais. Confira os links antes de remover ou substituir qualquer arquivo.

## Referências do sistema

O diretório `system/` contém referências de LightDM, boot, energia e hardware. O instalador de dotfiles não as restaura. As entradas do bootloader contêm identificadores da instalação original. A receita NVIDIA em `system/reference/nvidia-580xx-open-dkms/` está arquivada para manutenção manual.

Para usar Departure Mono no LightDM GTK Greeter, a fonte deve estar disponível no sistema. Faça backup de `/etc/lightdm/lightdm-gtk-greeter.conf` e ajuste somente `font-name=DepartureMono Nerd Font Mono 11` na seção `[greeter]`. A mudança aparece na próxima abertura do greeter.

## Manutenção

Revise `git status --short` e `git diff` após editar. Para conferir o instalador, rode `bash -n install.sh` e teste a aplicação com um HOME temporário. Para conferir os módulos detectados sem reiniciar a Polybar, use `~/.config/polybar/launch.sh --dry-run` dentro de uma sessão X11.

Benício Forno — [GitHub](https://github.com/benicioforno)
