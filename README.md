# Arch Linux — BSPWM Dotfiles

Configurações pessoais do meu ambiente Arch Linux com BSPWM, gerenciadas pelo GNU Stow e versionadas com Git.

O projeto foi desenvolvido originalmente para o Dell G15 5530, com suporte à restauração em outros computadores através de perfis de hardware e detecção automática de dispositivos.

## Ambiente

| Componente | Aplicativo |
|---|---|
| Distribuição | Arch Linux |
| Gerenciador de janelas | BSPWM |
| Atalhos | SXHKD |
| Barra | Polybar |
| Compositor | Picom |
| Shell | Fish |
| Terminal | Kitty |
| Editor | Neovim / LazyVim |
| Launcher | Rofi |
| Notificações | Dunst |
| Gerenciador de arquivos | Thunar |
| Navegador | Firefox |
| Display Manager | LightDM |
| Áudio | PipeWire / WirePlumber |
| Tema | Catppuccin Mocha |
| Ícones | Papirus |
| Cursor | Breeze Light |
| Fonte | JetBrainsMono Nerd Font |

## Recursos

- Gerenciamento de configurações com GNU Stow.
- Instalador interativo.
- Backup das configurações existentes.
- Recuperação de arquivos após conflitos na simulação do Stow.
- Perfis de hardware.
- Detecção automática de monitores.
- Módulos dinâmicos da Polybar.
- Controle de brilho via DDC/CI.
- Animações de desktops adaptadas à resolução.
- Listas organizadas de pacotes oficiais e AUR.
- Backup de configurações do sistema.
- PKGBUILD personalizado para NVIDIA 580 Open DKMS.

## Instalação

O instalador pressupõe uma instalação funcional do Arch Linux com acesso à internet e um usuário com permissões administrativas.

Instale as dependências iniciais:

```bash
sudo pacman -Syu --needed git base-devel stow github-cli
```

Como o repositório é privado, autentique-se no GitHub:

```bash
gh auth login
gh auth setup-git
```

Clone o repositório:

```bash
git clone https://github.com/benicioforno/arch-bspwm-dotfiles.git ~/.dotfiles
```

Execute o instalador:

```bash
cd ~/.dotfiles
chmod +x install.sh
./install.sh
```

Não execute o instalador como root.

## Menu do instalador

| Opção | Função |
|---|---|
| 1 | Instalar pacotes oficiais |
| 2 | Instalar Paru e pacotes AUR |
| 3 | Configurar perfil de hardware |
| 4 | Restaurar dotfiles com GNU Stow |
| 5 | Instalar bspwm-slidefx |
| 6 | Configurar serviços systemd |
| 7 | Verificar drivers NVIDIA |
| 8 | Instalação completa do ambiente |
| 9 | Instalar componentes do sistema |
| 0 | Sair |

A instalação completa não inclui a restauração automática dos drivers NVIDIA, das configurações críticas do sistema ou dos componentes opcionais da opção 9.

## Perfis de hardware

### Default

Perfil genérico destinado a outros computadores.

Utiliza configuração automática dos monitores e seleção dinâmica dos módulos da Polybar.

### Dell G15

Perfil desenvolvido para o Dell G15 5530:

- Intel Core i5-13450HX.
- NVIDIA RTX 3050 Laptop GPU, 6 GB.
- 32 GB de RAM.
- Monitor externo AOC 27G50F.
- Resolução de 1920 × 1080 a 144 Hz.

O perfil mantém a configuração específica do monitor externo quando disponível.

O perfil selecionado fica armazenado localmente em:

```text
~/.config/bspwm/profile
```

Esse arquivo não é versionado.

## Estrutura do repositório

```text
.dotfiles/
├── autostart/
├── bspwm/
├── btop/
├── dunst/
├── fastfetch/
├── fish/
├── gtk/
├── icons/
├── kitty/
├── mangohud/
├── mimeapps/
├── nvim/
├── openrgb/
├── packages/
│   ├── custom/
│   ├── hardware/
│   ├── aur-helper.txt
│   ├── aur.txt
│   ├── pacman.txt
│   ├── system.txt
│   └── versions.txt
├── picom/
├── polybar/
├── rofi/
├── sxhkd/
├── system/
│   ├── boot/
│   ├── etc/
│   ├── hardware/
│   └── services/
├── themes/
├── thunar/
├── vkbasalt/
├── wallpapers/
├── xresources/
├── install-slidefx.sh
├── install.sh
├── migrate.fish
└── README.md
```

## GNU Stow

Os arquivos de configuração são armazenados no repositório e vinculados ao diretório pessoal através de links simbólicos.

Para aplicar um módulo individualmente:

```bash
cd ~/.dotfiles
stow -n -v -t "$HOME" kitty
stow -v -t "$HOME" kitty
```

O primeiro comando simula a operação.

Para remover os links de um módulo:

```bash
stow -D -t "$HOME" kitty
```

Evite utilizar `stow --adopt` sem compreender suas consequências.

OpenRGB e Autostart são módulos opcionais e não fazem parte da restauração padrão.

## Backups

Durante a restauração, o instalador cria um diretório privado de backup no HOME:

```text
~/.dotfiles-backup.XXXXXXXX/
```

Esse diretório contém cópias das configurações anteriores e, quando aplicável, os arquivos originais movidos para `originals/`.

Se ocorrer um conflito durante a simulação do Stow, o instalador tenta recuperar as configurações originais.

Não exclua os backups antes de confirmar que o ambiente restaurado funciona corretamente.

## Pacotes

As listas de pacotes estão separadas por finalidade:

- `pacman.txt`: aplicativos e ambiente gráfico.
- `aur.txt`: aplicativos do AUR.
- `aur-helper.txt`: referência do gerenciador Paru.
- `system.txt`: kernels e infraestrutura do sistema.
- `hardware/`: componentes específicos de hardware.
- `custom/`: receitas de compilação personalizadas.
- `versions.txt`: registro histórico das versões instaladas.

O registro de versões não representa um mecanismo de instalação de versões antigas.

## NVIDIA

O repositório contém um PKGBUILD personalizado para o driver NVIDIA 580.196.11 Open DKMS.

```text
packages/custom/nvidia-580xx-open-dkms/PKGBUILD
```

A instalação do driver é manual.

Antes de instalar ou atualizar, verifique a compatibilidade entre:

- Kernel.
- Headers.
- Módulos DKMS.
- Driver NVIDIA.
- Bibliotecas NVIDIA de 64 e 32 bits.

O instalador bloqueia operações automáticas de instalação de pacotes quando existem pacotes ou grupos definidos em `IgnorePkg` ou `IgnoreGroup`.

Não remova esses bloqueios indiscriminadamente.

## Configurações do sistema

O diretório `system/` contém referências e backups de:

- Pacman.
- Mkinitcpio.
- Systemd-boot.
- LightDM.
- ZRAM.
- UFW.
- Módulos do kernel.
- Idioma e teclado.
- Fuso horário.
- Serviços systemd.
- Informações de hardware.
- Grupos e permissões.

Esses arquivos não são restaurados automaticamente.

As entradas do bootloader contêm identificadores de partições específicos da instalação original. Devem ser adaptadas antes de serem utilizadas em outro sistema.

## Atualizar os dotfiles

As alterações realizadas nos arquivos vinculados pelo Stow também serão refletidas no repositório.

Para revisar e salvar alterações:

```bash
cd ~/.dotfiles
git status
git diff
```

Adicione somente os arquivos desejados:

```bash
git add caminho/do/arquivo
git commit -m "Update dotfiles configuration"
git push
```

## Testes realizados

- Validação da sintaxe do instalador.
- Menu interativo.
- Proteção do IgnorePkg.
- Detecção de hardware.
- Backup de configurações existentes.
- Restauração isolada dos 20 módulos.
- Integridade dos backups.
- Detecção de conflitos.
- Recuperação após conflito durante a simulação.
- Restauração repetida.
- Preservação de links simbólicos existentes.
- Verificação de links quebrados.

## Limitações conhecidas

- A instalação completa de pacotes e serviços ainda não foi testada em uma instalação limpa do Arch Linux.
- A recuperação após interrupção abrupta durante a aplicação efetiva do Stow não foi validada.
- O monitoramento de GPU na Polybar está implementado apenas para NVIDIA.
- A seleção DDC/CI prioriza o primeiro monitor detectado.
- Algumas configurações dependem do hardware original.
- Diretórios inteiros vinculados pelo Stow podem expor arquivos locais não versionados.
- A disponibilidade futura dos pacotes e versões do AUR não é garantida.

## Autor

Benício Forno — [GitHub](https://github.com/benicioforno)

Repositório pessoal de configurações, desenvolvido para facilitar a manutenção, a reinstalação e a portabilidade do ambiente Arch Linux.
