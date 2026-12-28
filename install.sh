#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ACCESS_KEY="arch-setup-key"

pause_and_reboot() {
  echo ""
  echo "==> Execução finalizada. Reiniciando o sistema em 5 segundos..."
  sleep 5
  sudo systemctl reboot
}

check_key() {
  local typed_key=""
  read -r -s -p "Digite a chave de acesso para continuar: " typed_key
  echo ""

  if [[ "$typed_key" != "$ACCESS_KEY" ]]; then
    echo "Chave inválida. Encerrando." >&2
    exit 1
  fi
}

run_script() {
  local script_name="$1"
  local script_path="$REPO_DIR/$script_name"

  if [[ ! -f "$script_path" ]]; then
    echo "Arquivo não encontrado: $script_path" >&2
    exit 1
  fi

  chmod +x "$script_path"
  echo ""
  echo "==> Executando $script_name..."
  "$script_path"
}

check_key

echo ""
echo "Olá, ${USER}! Bem-vindo ao arch-base-setup."
echo ""
echo "[ 1 ] Iniciar Instalação"
echo "[ 2 ] Executar operação específica"
echo "[ 3 ] Sair"
read -r -p "Escolha uma opção: " main_choice

case "$main_choice" in
  1)
    run_script "system_base.sh"
    run_script "flatpak.sh"
    run_script "cli-utils.sh"
    pause_and_reboot
    ;;
  2)
    echo ""
    echo "Escolha a operação específica:"
    echo "[ 1 ] system_base.sh"
    echo "[ 2 ] flatpak.sh"
    echo "[ 3 ] cli-utils.sh"
    read -r -p "Opção: " sub_choice

    case "$sub_choice" in
      1) run_script "system_base.sh" ;;
      2) run_script "flatpak.sh" ;;
      3) run_script "cli-utils.sh" ;;
      *)
        echo "Opção inválida." >&2
        exit 1
        ;;
    esac

    pause_and_reboot
    ;;
  3)
    echo "Saindo..."
    exit 0
    ;;
  *)
    echo "Opção inválida." >&2
    exit 1
    ;;
esac
