#!/usr/bin/env bash
set -euo pipefail

# Atualiza o Arch Linux, instala utilitários base e permite escolher
# drivers/GPU e (opcionalmente) uma interface gráfica sem acoplar o script.

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PKGS_FILE="${PKGS_FILE:-$REPO_DIR/pacotes.txt}"

# Flags opcionais via ambiente ou argumentos:
#   --desktop=none|kde|xfce|cinnamon
#   --gpu=auto|intel|amd|nvidia|none
#   --no-flatpak
DESKTOP_CHOICE="${DESKTOP_CHOICE:-none}"
GPU_CHOICE="${GPU_CHOICE:-auto}"
ENABLE_FLATPAK=1

for arg in "$@"; do
  case "$arg" in
    --desktop=*) DESKTOP_CHOICE="${arg#*=}" ;;
    --gpu=*)     GPU_CHOICE="${arg#*=}" ;;
    --no-flatpak) ENABLE_FLATPAK=0 ;;
    *)
      echo "Parâmetro desconhecido: $arg" >&2
      exit 1
      ;;
  esac
done

require_arch() {
  if [[ ! -f /etc/arch-release ]]; then
    echo "Este script foi feito para Arch Linux." >&2
    exit 1
  fi
}

update_system() {
  echo "==> Atualizando espelhos e sistema base..."
  sudo pacman -Syu --needed base-devel git curl unzip
}

detect_gpu() {
  if [[ "$GPU_CHOICE" != "auto" ]]; then
    echo "$GPU_CHOICE"
    return
  fi

  if ! command -v lspci >/dev/null 2>&1; then
    echo "none"
    return
  fi

  local vga
  vga="$(lspci -nn | grep -iE 'vga|3d|display' || true)"

  if grep -qi 'nvidia' <<< "$vga"; then
    echo "nvidia"
  elif grep -qiE 'amd|ati|radeon' <<< "$vga"; then
    echo "amd"
  elif grep -qi 'intel' <<< "$vga"; then
    echo "intel"
  else
    echo "none"
  fi
}

install_drivers() {
  local gpu
  gpu="$(detect_gpu)"
  local driver_pkgs=(pciutils usbutils exfatprogs)

  case "$gpu" in
    intel)
      driver_pkgs+=(mesa vulkan-intel intel-media-driver)
      ;;
    amd)
      driver_pkgs+=(mesa vulkan-radeon libva-mesa-driver)
      ;;
    nvidia)
      driver_pkgs+=(nvidia-dkms nvidia-utils lib32-nvidia-utils)
      ;;
    none)
      ;;
    *)
      echo "Opção de GPU inválida: $gpu" >&2
      exit 1
      ;;
  esac

  echo "==> Instalando utilitários de hardware e drivers ($gpu)..."
  sudo pacman -S --needed "${driver_pkgs[@]}"
}

install_desktop() {
  case "$DESKTOP_CHOICE" in
    none)
      echo "==> Sem interface gráfica (modo CLI/base)."
      ;;
    kde)
      echo "==> Instalando base KDE Plasma..."
      sudo pacman -S --needed plasma-meta konsole dolphin
      ;;
    xfce)
      echo "==> Instalando base XFCE..."
      sudo pacman -S --needed xfce4 xfce4-goodies lightdm lightdm-gtk-greeter
      ;;
    cinnamon)
      echo "==> Instalando base Cinnamon..."
      sudo pacman -S --needed cinnamon lightdm lightdm-gtk-greeter
      ;;
    *)
      echo "Interface inválida: $DESKTOP_CHOICE" >&2
      exit 1
      ;;
  esac
}

install_list_packages() {
  [[ -f "$PKGS_FILE" ]] || return 0

  mapfile -t PACMAN_PKGS < <(
    awk '
      /^#[[:space:]]*pacman/  { section="pacman"; next }
      /^#[[:space:]]*flatpak/ { section="flatpak"; next }
      /^[[:space:]]*(#|$)/    { next }
      section == "pacman"     { print $1 }
    ' "$PKGS_FILE"
  )

  if (( ${#PACMAN_PKGS[@]} > 0 )); then
    echo "==> Instalando pacotes de pacotes.txt..."
    sudo pacman -S --needed "${PACMAN_PKGS[@]}"
  fi

  if (( ENABLE_FLATPAK == 1 )) && command -v flatpak >/dev/null 2>&1; then
    mapfile -t FLATPAK_PKGS < <(
      awk '
        /^#[[:space:]]*pacman/  { section="pacman"; next }
        /^#[[:space:]]*flatpak/ { section="flatpak"; next }
        /^[[:space:]]*(#|$)/    { next }
        section == "flatpak"    { print $1 }
      ' "$PKGS_FILE"
    )

    if (( ${#FLATPAK_PKGS[@]} > 0 )); then
      flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
      flatpak install -y --or-update flathub "${FLATPAK_PKGS[@]}"
    fi
  fi
}

require_arch
update_system
install_drivers
install_desktop
install_list_packages

echo "==> Etapa 01 concluída."
