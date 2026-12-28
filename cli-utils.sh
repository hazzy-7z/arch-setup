#!/usr/bin/env bash
set -euo pipefail

# 03-cli-utils.sh
# Instala btop e fastfetch no Arch Linux e cria uma config simples do fastfetch.
# Sem IA e independente de interface gráfica.

require_arch() {
  if [[ ! -f /etc/arch-release ]]; then
    echo "Este script foi feito para Arch Linux." >&2
    exit 1
  fi
}

install_cli_utils() {
  local pkgs=(btop fastfetch)

  echo "==> Instalando utilitários CLI (${pkgs[*]})..."
  sudo pacman -S --needed "${pkgs[@]}"
}

setup_fastfetch_config() {
  local cfg_dir="$HOME/.config/fastfetch"
  local cfg_file="$cfg_dir/config.jsonc"

  mkdir -p "$cfg_dir"

  if [[ -f "$cfg_file" ]]; then
    echo "==> Config do fastfetch já existe em $cfg_file (mantendo)."
    return 0
  fi

  cat > "$cfg_file" <<'EOF'
{
  "$schema": "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json",
  "logo": {
    "padding": {
      "top": 1,
      "left": 2
    }
  },
  "display": {
    "separator": " -> "
  },
  "modules": [
    "title",
    "separator",
    "os",
    "kernel",
    "uptime",
    "packages",
    "shell",
    "display",
    "de",
    "wm",
    "cpu",
    "memory",
    "disk",
    "localip",
    "break",
    "colors"
  ]
}
EOF

  echo "==> Config inicial criada em $cfg_file"
}

require_arch
install_cli_utils
setup_fastfetch_config

echo "==> Etapa 03 concluída."
