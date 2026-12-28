
# ARCH-SETUP

Kit enxuto e autônomo de pós-instalação para **Arch Linux** (modo dev casual), sem dependência de IA e independente de interface gráfica (DE).

  

## Estrutura do repositório

-   **`install.sh`** — Menu principal, validação da chave de acesso, orquestração das etapas e reinicialização.
    
-   **`system_base.sh`** — Atualização do sistema, detecção/instalação de drivers de GPU e base opcional de interface gráfica.
    
-   **`flatpak.sh`** — Habilitação do Flatpak/Flathub e instalação de ferramentas gráficas de gerenciamento.
    
-   **`cli-utils.sh`** — Instalação de utilitários de terminal e criação da configuração inicial.
    
-   **`README.md`** — Resumo operacional, avisos e referência rápida.
    

## Como executar

1.  Revise os arquivos antes de rodar para garantir que os pacotes combinam com o seu ambiente.
    
2.  Dê permissão de execução apenas ao orquestrador (`install.sh`).
    
3.  Inicie o fluxo pelo terminal e informe a chave solicitada.
    

## Menu e operações

Após validar a chave, o script cumprimenta o usuário atual e apresenta três caminhos:

  

-   **`[ 1 ] Iniciar Instalação`** — Roda em sequência `system_base.sh`, `flatpak.sh` e `cli-utils.sh`.
    
-   **`[ 2 ] Executar operação específica`** — Abre o submenu para executar isoladamente `system_base.sh`, `flatpak.sh` ou `cli-utils.sh`.
    
-   **`[ 3 ] Sair`** — Encerra o script imediatamente, sem alterações nem reinício.
    

## Reboot automático

Ao concluir a opção **`1`** ou qualquer etapa da opção **`2`**, o `install.sh` aguarda uma breve contagem regressiva e reinicia a máquina via `systemctl reboot`. Na opção **`3`**, não há reinicialização. Salve arquivos abertos e confira sessões ou montagens antes de confirmar.

  

## Como cada código funciona

### 1. `install.sh` — Orquestrador, trava e reboot

-   **Modo estrito:** interrompe a execução se houver variável indefinida, falha de comando ou erro em _pipe_.
    
-   **Localização relativa:** resolve o diretório do próprio repositório para encontrar os demais scripts mesmo se chamado de fora da pasta.
    
-   **Bloqueio inicial:** lê a chave de forma oculta no terminal e aborta antes de qualquer alteração se não corresponder.
    
-   **Roteamento de menu:** cumprimenta o usuário e direciona para a sequência completa, para uma etapa avulsa ou para saída limpa.
    
-   **Preparo e chamada:** valida a existência do script alvo, ajusta a permissão de execução e o invoca em sequência.
    
-   **Encerramento com reboot:** após concluir a opção `1` ou qualquer item da opção `2`, dispara a espera e o reinício do sistema.
    

### 2. `system_base.sh` — Base, drivers e DE opcional

-   **Guarda de distribuição:** confirma que o ambiente é Arch Linux antes de prosseguir.
    
-   **Parâmetros neutros:** aceita escolhas por linha de comando ou ambiente para interface gráfica, GPU e uso de Flatpak, sem travar em um único perfil.
    
-   **Atualização e base:** sincroniza e atualiza os pacotes com `--needed` junto ao conjunto mínimo para compilar e baixar fontes.
    
-   **Detecção de vídeo:** consulta o barramento de vídeo quando em modo automático (ou respeita a escolha manual) e reúne pacotes de suporte gráfico e sistemas de arquivos como `exfatprogs`.
    
-   **Interface sob demanda:** só instala pacotes de ambiente gráfico quando explicitamente solicitado, sem ativar gerenciador de login automaticamente.
    
-   **Leitura de lista:** separa entradas de `pacotes.txt` por seção (`pacman` e `flatpak`), ignorando comentários e linhas em branco.
    

### 3. `flatpak.sh` — Camada Flatpak, Bazaar e Flatseal

-   **Instalação nativa:** baixa `flatpak`, `bazaar` e `flatseal` pelos repositórios oficiais do Arch, sem depender de Snap ou AUR.
    
-   **Escopo de usuário:** registra o Flathub no nível do usuário para manter os aplicativos isolados do restante do sistema.
    

### 4. `cli-utils.sh` — `btop`, `fastfetch` e config inicial

-   **Utilitários de terminal:** instala `btop` para monitoramento e `fastfetch` para resumo do sistema.
    
-   **Configuração idempotente:** cria o arquivo inicial do `fastfetch` com ajustes simples (separador, margens e módulos básicos) apenas se ele ainda não existir, preservando edições manuais.
    

> **Aviso de segurança:** manter a chave em texto puro no repositório serve apenas como confirmação simples de uso local. Antes de publicar o projeto no GitHub, remova ou mova essa validação para fora do código.
> 
>   

##### **Chave de acesso:** `arch-setup-key`



##### Créditos - Autor: **[hazzy-7z](https://github.com/hazzy-7z)**
