#!/usr/bin/env bash
set -euo pipefail

# Instala suporte a Flatpak, configura o Flathub e instala Bazaar e Flatseal.
# Não depende de IA e não força um ambiente gráfico específico.

require_arch() {
  if [[ ! -f /etc/arch-release ]]; then
    echo "Este script foi feito para Arch Linux." >&2
    exit 1
  fi
}

install_flatpak_stack() {
  echo "==> Instalando flatpak, bazaar e flatseal..."
  sudo pacman -S --needed flatpak bazaar flatseal
}

configure_flathub() {
  echo "==> Configurando repositório Flathub (nível de usuário)..."
  flatpak remote-add --user --if-not-exists flathub \
    https://dl.flathub.org/repo/flathub.flatpakrepo
}

require_arch
install_flatpak_stack
configure_flathub

echo "==> Etapa 02 concluída. Recomendado encerrar a sessão ou reiniciar para o XDG/portais."
