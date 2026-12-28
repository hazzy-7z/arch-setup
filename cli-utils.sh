#!/usr/bin/env bash
set -euo pipefail

# cli-utils.sh
# Instala btop, fastfetch (+ config inicial), ecossistema Git
# e opções de Python para Arch Linux (sem IA e independente de DE).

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

install_git_stack() {
  local git_pkgs=(
    git
    git-lfs
    github-cli
    lazygit
    tig
  )

  echo "==> Instalando ferramentas relacionadas ao Git (${git_pkgs[*]})..."
  sudo pacman -S --needed "${git_pkgs[@]}"

  if command -v git-lfs >/dev/null 2>&1; then
    git lfs install --skip-repo || true
  fi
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

install_python_options() {
  local py_choice=""

  echo ""
  echo "Escolha o perfil de Python:"
  echo "[ 1 ] Bibliotecas essenciais"
  echo "[ 2 ] Bibliotecas essenciais e avançadas"
  echo "[ 3 ] Todas as bibliotecas (em venv isolado)"
  echo "[ 4 ] Não instalar Python"
  read -r -p "Opção: " py_choice

  case "$py_choice" in
    1)
      echo "==> Instalando Python + bibliotecas essenciais (via pacman)..."
      sudo pacman -S --needed \
        python \
        python-pip \
        python-requests \
        python-urllib3 \
        python-dotenv \
        python-rich
      ;;
    2)
      echo "==> Instalando Python + bibliotecas essenciais e avançadas..."
      sudo pacman -S --needed \
        python \
        python-pip \
        python-requests \
        python-urllib3 \
        python-dotenv \
        python-rich \
        python-httpx \
        python-pydantic \
        python-numpy \
        python-pandas \
        python-pytest \
        python-virtualenv
      ;;
    3)
      local venv_dir="$HOME/.venvs/arch-base-setup"
      echo "==> Instalando base Python e criando ambiente isolado em $venv_dir..."
      sudo pacman -S --needed \
        python \
        python-pip \
        python-virtualenv \
        python-wheel \
        base-devel

      python -m venv "$venv_dir"
      "$venv_dir/bin/pip" install --upgrade pip
      "$venv_dir/bin/pip" install \
        requests httpx urllib3 python-dotenv rich typer click \
        pydantic numpy pandas scipy matplotlib pytest ruff mypy \
        beautifulsoup4 lxml pillow openpyxl
      echo "==> Ambiente pronto. Ative com: source \"$venv_dir/bin/activate\""
      ;;
    4)
      echo "==> Pulando instalação de Python."
      ;;
    *)
      echo "Opção de Python inválida." >&2
      exit 1
      ;;
  esac
}

require_arch
install_cli_utils
install_git_stack
setup_fastfetch_config
install_python_options

echo "==> Etapa cli-utils concluída."
