#!/bin/bash
# ============================================================
# 💻 Instalação automatizada de programas no Omarchy
# ------------------------------------------------------------
# - Instala pacotes via pacman e AUR
# - Permite escolher entre yay e paru
# - Instala o helper AUR escolhido caso necessário
# - Mantém execução segura e limpa
# ============================================================

set -e

# Cores
GREEN="\e[32m"
YELLOW="\e[33m"
RED="\e[31m"
RESET="\e[0m"

# Lista de pacotes oficiais (pacman)
PACMAN_PKGS=(
  # Omarchy
  omacut
  fantasi
  aether
  omawrite
  hype
  signed
  monologue
  obsidian
  brave-origin-bin

  # Shells
  fish
  fisher
  fzf
  eza
  bat
  less
  zoxide
  starship

  # Desenvolvimento / Programação
  jdk-openjdk
  rust
  rust-src
  rust-analyzer
  github-cli
  go
  gopls
  nodejs
  nvm
  npm
  zed
  typescript

  # Containers / DevOps
  docker
  docker-compose
  lazydocker
  lazygit

  # Segurança / Hacking
  aircrack-ng
  nmap
  rustscan
  openbsd-netcat
  exploitdb
  # metasploit
  sqlmap
  whois
  hydra
  foremost
  gobuster

  # Comunicação
  discord
  telegram-desktop
  ladybird-bin

  # Bancos de dados
  # postgresql

  # Áudio / Vídeo
  vlc
  vlc-plugins-all
  vlc-plugin-ass
  vlc-plugin-freetype
  spotify
  ffmpeg
  gst-plugins-good
  gst-plugins-bad
  gst-plugins-ugly
  gst-libav
  x264
  x265
  libdvdcss
  libdvdread
  libdvdnav

  # Downloads / Torrent
  qbittorrent

  # IA
  openai-codex
  opencode
  grok-build-bin
)

# Lista de pacotes do AUR
AUR_PKGS=(
  moonbit
  ngrok
)

# Verifica se é root
if [[ $EUID -ne 0 ]]; then
  echo -e "${RED}⚠️ Por favor, execute como root:${RESET}"
  echo "sudo $0"
  exit 1
fi

# Identifica o usuário que executou o sudo
TARGET_USER="${SUDO_USER:-$(logname 2>/dev/null || true)}"

if [[ -z "$TARGET_USER" || "$TARGET_USER" == "root" ]]; then
  echo -e "${RED}❌ Não foi possível identificar o usuário normal.${RESET}"
  exit 1
fi

echo -e "${YELLOW}🔄 Atualizando o sistema...${RESET}"
pacman -Syu --noconfirm || {
  echo -e "${RED}❌ Falha ao atualizar o sistema.${RESET}"
  exit 1
}

echo -e "${YELLOW}📦 Instalando pacotes oficiais...${RESET}"
pacman -S --noconfirm --needed "${PACMAN_PKGS[@]}"

# Escolha do gerenciador AUR
echo
echo -e "${YELLOW}🔍 Escolha seu gerenciador AUR:${RESET}"
echo
echo "1) Yay"
echo "2) Paru"
echo

while true; do
  read -rp "Digite sua opção (1 ou 2): " AUR_CHOICE

  case "$AUR_CHOICE" in
  1)
    AUR_HELPER="yay"
    AUR_REPO="https://aur.archlinux.org/yay.git"
    break
    ;;
  2)
    AUR_HELPER="paru"
    AUR_REPO="https://aur.archlinux.org/paru.git"

    echo
    echo -e "${YELLOW}⚠️ A instalação do Paru pode demorar.${RESET}"
    echo "Isso acontece porque o pacote precisa ser compilado durante a instalação."
    echo

    read -rp "Deseja continuar? (s/N): " CONFIRM

    if [[ "$CONFIRM" =~ ^[sS]$ ]]; then
      break
    fi
    ;;
  *)
    echo -e "${RED}❌ Opção inválida. Escolha 1 ou 2.${RESET}"
    ;;
  esac
done

echo
echo -e "${GREEN}🎯 Helper selecionado: $AUR_HELPER${RESET}"

# Verifica se o helper escolhido já está instalado
if ! command -v "$AUR_HELPER" >/dev/null 2>&1; then

  echo -e "${YELLOW}📦 Instalando dependências necessárias...${RESET}"
  pacman -S --needed --noconfirm git base-devel

  echo -e "${YELLOW}🔧 Instalando $AUR_HELPER...${RESET}"

  runuser -u "$TARGET_USER" -- bash -c '
    TMP_DIR=$(mktemp -d)
    trap "rm -rf \"$TMP_DIR\"" EXIT

    git clone "'"$AUR_REPO"'" "$TMP_DIR/'"$AUR_HELPER"'"
    cd "$TMP_DIR/'"$AUR_HELPER"'"
    makepkg -si --noconfirm# Virtualização

  # Emulação / Wine
  '

  if ! command -v "$AUR_HELPER" >/dev/null 2>&1; then
    echo -e "${RED}❌ Falha ao instalar $AUR_HELPER.${RESET}"
    exit 1
  fi

else
  echo -e "${GREEN}✅ $AUR_HELPER já está instalado.${RESET}"
fi

echo -e "${GREEN}🎯 Usando AUR helper: $AUR_HELPER${RESET}"

# Instalação dos pacotes AUR
if [[ ${#AUR_PKGS[@]} -gt 0 ]]; then
  echo -e "${YELLOW}🌐 Instalando pacotes do AUR...${RESET}"

  runuser -u "$TARGET_USER" -- "$AUR_HELPER" \
    -S --noconfirm --needed "${AUR_PKGS[@]}"
fi

echo
echo -e "${GREEN}✅ Tudo instalado com sucesso!${RESET}"
