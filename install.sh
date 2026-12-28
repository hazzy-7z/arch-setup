#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ACCESS_KEY="arch-setup-key"

pause_and_reboot() {
  local answer=""
  echo ""
  echo "==> Execucao finalizada."
  read -r -p "Deseja reiniciar o sistema agora? [s/N]: " answer

  case "${answer,,}" in
    s|sim|y|yes)
      echo "==> Reiniciando o sistema em 3 segundos..."
      sleep 3
      sudo systemctl reboot
      ;;
    *)
      echo "==> Reboot cancelado. Voce pode reiniciar manualmente depois."
      ;;
  esac
}

check_key() {
  local typed_key=""
  read -r -s -p "Digite a chave de acesso para continuar: " typed_key
  echo ""

  if [[ "$typed_key" != "$ACCESS_KEY" ]]; then
    echo "Chave invalida. Encerrando." >&2
    exit 1
  fi
}

run_script() {
  local script_name="$1"
  local script_path="$REPO_DIR/$script_name"

  if [[ ! -f "$script_path" ]]; then
    echo "Arquivo nao encontrado: $script_path" >&2
    exit 1
  fi

  chmod +x "$script_path"
  echo ""
  echo "==> Executando $script_name..."
  "$script_path"
}

check_key

echo ""
echo "Ola, ${USER}! Bem-vindo ao arch-base-setup."
echo ""
echo "[ 1 ] Iniciar Instalacao"
echo "[ 2 ] Executar operacao especifica"
echo "[ 3 ] Sair"
read -r -p "Escolha uma opcao: " main_choice

case "$main_choice" in
  1)
    run_script "system_base.sh"
    run_script "flatpak.sh"
    run_script "cli-utils.sh"
    pause_and_reboot
    ;;
  2)
    echo ""
    echo "Escolha a operacao especifica:"
    echo "[ 1 ] system_base.sh"
    echo "[ 2 ] flatpak.sh"
    echo "[ 3 ] cli-utils.sh"
    read -r -p "Opcao: " sub_choice

    case "$sub_choice" in
      1) run_script "system_base.sh" ;;
      2) run_script "flatpak.sh" ;;
      3) run_script "cli-utils.sh" ;;
      *)
        echo "Opcao invalida." >&2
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
    echo "Opcao invalida." >&2
    exit 1
    ;;
esac
