# arch-base-setup

Kit enxuto e autônomo de pós-instalação para **Arch Linux**, independente de interface gráfica (DE).

## Estrutura do repositório

- **`install.sh`** — Menu principal, validação da chave de acesso, orquestração das etapas e reinicialização.
- **`system_base.sh`** — Atualização do sistema, detecção/instalação de drivers de GPU e base opcional de interface gráfica.
- **`flatpak.sh`** — Habilitação do Flatpak/Flathub e instalação de ferramentas gráficas de gerenciamento.
- **`cli-utils.sh`** — Instalação de utilitários de terminal, ecossistema Git, opções de Python e configuração inicial.
- **`README.md`** — Resumo operacional, avisos e referência rápida.

## O que é necessário para o código funcionar

- **Sistema operacional:** Arch Linux (ou derivada compatível com `pacman`, com `/etc/arch-release`).
- **Permissões:** usuário com acesso ao `sudo` configurado e senha da conta.
- **Rede:** conexão ativa com a internet para sincronizar repositórios, baixar pacotes e configurar o Flathub.
- **Ferramentas base:** `bash` (com suporte a `mapfile` e `set -euo pipefail`), `coreutils`, `awk`, `grep`, `sudo` e `systemd` (para `systemctl reboot`).
- **Opcional para detecção automática de GPU:** `pciutils` (`lspci`). Se o pacote não estiver instalado, você ainda pode passar a GPU manualmente via flag.
- **Opcional para listas declarativas:** arquivo `pacotes.txt` na raiz do repositório, caso queira usar a leitura automática de seções no `system_base.sh`.
- **Espaço e integridade:** arquivos abertos salvos antes de confirmar o reboot e disco com espaço livre suficiente para pacotes e eventual ambiente virtual Python (`~/.venvs/arch-base-setup`).

## Como baixar e executar com `git clone`

1. Instale o `git` (se ainda não estiver presente) e clone o repositório:

   ```bash
   sudo pacman -S --needed git
   git clone [https://github.com/hazzy-7z/arch-base-setup.git](https://github.com/hazzy-7z/arch-base-setup.git)
   cd arch-base-setup

```

2. Revise os scripts antes de executar para confirmar pacotes, drivers e flags do seu ambiente.
3. Dê permissão de execução apenas ao orquestrador (`install.sh`):
```bash
chmod +x install.sh

```


4. Inicie o fluxo no terminal e informe a chave solicitada:
```bash
./install.sh

```



## Menu e operações

Após validar a chave, o script cumprimenta o usuário atual e apresenta três caminhos:

* **`[ 1 ] Iniciar Instalação`** — Roda em sequência `system_base.sh`, `flatpak.sh` e `cli-utils.sh`.
* **`[ 2 ] Executar operação específica`** — Abre o submenu para executar isoladamente `system_base.sh`, `flatpak.sh` ou `cli-utils.sh`.
* **`[ 3 ] Sair`** — Encerra o script imediatamente, sem alterações nem reinício.

## Reboot automático

Ao concluir a opção **`1`** ou qualquer etapa da opção **`2`**, o `install.sh` pergunta se você deseja reiniciar. Se confirmar, aguarda **3 segundos** e reinicia a máquina via `systemctl reboot`. Na opção **`3`** (ou se recusar a confirmação), não há reinicialização. Salve arquivos abertos e confira sessões ou montagens antes de confirmar.

## Como cada código funciona

### 1. `install.sh` — Orquestrador, trava e reboot

* **Modo estrito:** interrompe a execução se houver variável indefinida, falha de comando ou erro em *pipe*.
* **Localização relativa:** resolve o diretório do próprio repositório para encontrar os demais scripts mesmo se chamado de fora da pasta.
* **Bloqueio inicial:** lê a chave de forma oculta no terminal e aborta antes de qualquer alteração se não corresponder.
* **Roteamento de menu:** cumprimenta o usuário e direciona para a sequência completa, para uma etapa avulsa ou para saída limpa.
* **Preparo e chamada:** valida a existência do script alvo, ajusta a permissão de execução e o invoca em sequência.
* **Confirmação e reboot:** após concluir a opção `1` ou qualquer item da opção `2`, pede autorização; se aceita, espera 3 segundos e reinicia o sistema.

### 2. `system_base.sh` — Base, drivers e DE opcional

* **Guarda de distribuição:** confirma que o ambiente é Arch Linux antes de prosseguir.
* **Parâmetros neutros:** aceita escolhas por linha de comando ou ambiente para interface gráfica, GPU e uso de Flatpak, sem travar em um único perfil.
* **Atualização e base:** sincroniza e atualiza os pacotes com `--needed` junto ao conjunto mínimo para compilar e baixar fontes.
* **Detecção de vídeo:** consulta o barramento de vídeo quando em modo automático (ou respeita a escolha manual) e reúne pacotes de suporte gráfico e sistemas de arquivos como `exfatprogs`.
* **Interface sob demanda:** só instala pacotes de ambiente gráfico quando explicitamente solicitado, sem ativar gerenciador de login automaticamente.
* **Leitura de lista:** separa entradas de `pacotes.txt` por seção (`pacman` e `flatpak`), ignorando comentários e linhas em branco.

### 3. `flatpak.sh` — Camada Flatpak, Bazaar e Flatseal

* **Instalação nativa:** baixa `flatpak`, `bazaar` e `flatseal` pelos repositórios oficiais do Arch, sem depender de Snap ou AUR.
* **Escopo de usuário:** registra o Flathub no nível do usuário para manter os aplicativos isolados do restante do sistema.

### 4. `cli-utils.sh` — `btop`, Git, opções de Python e config inicial

* **Utilitários de terminal:** instala `btop` para monitoramento e `fastfetch` para resumo do sistema.
* **Ecossistema Git:** instala `git`, `git-lfs` (com inicialização de usuário), `github-cli`, `lazygit` e `tig` pelos repositórios oficiais.
* **Perfis de Python:** oferece 4 opções — bibliotecas essenciais, essenciais e avançadas, todas as bibliotecas em ambiente virtual isolado (`~/.venvs/arch-base-setup`), ou não instalar Python.
* **Configuração idempotente:** cria o arquivo inicial do `fastfetch` com ajustes simples (separador, margens e módulos básicos) apenas se ele ainda não existir, preservando edições manuais.

> **Aviso de segurança:** manter a chave em texto puro no repositório serve apenas como confirmação simples de uso local. Antes de publicar o projeto no GitHub, remova ou mova essa validação para fora do código.

**Chave de acesso:** `arch-setup-key`

## Créditos

* Autor: **[hazzy-7z](https://github.com/hazzy-7z)**

```

<ElicitationsGroup message="Se quiser avançar com o repositório:">
  <Elicitation label="Adicionar arquivo pacotes.txt de exemplo" query="Crie um exemplo enxuto de pacotes.txt compatível com o system_base.sh do arch-base-setup."/>
  <Elicitation label="Comandos para subir no GitHub" query="Me passe os comandos git para commitar e enviar essas alterações para [https://github.com/hazzy-7z/arch-base-setup.git](https://github.com/hazzy-7z/arch-base-setup.git)."/>
</ElicitationsGroup>

```
