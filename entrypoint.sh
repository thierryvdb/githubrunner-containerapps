#!/bin/bash

# Este script configura e executa o GitHub Actions runner,
# e também inicia um servidor web Apache.

# Encerra o script imediatamente se um comando falhar.
set -e

# --- Configuração ---
# Conforme solicitado, estes valores estão fixos no código.
#REPO_URL="https://github.com/thierryvdb/githubrunner-containerapps"

# ATENÇÃO: Fixar tokens no código é uma prática de segurança ruim.
# É altamente recomendável usar variáveis de ambiente ou secrets.
#RUNNER_TOKEN="000000000"
# Inicia o servidor web Apache em segundo plano.
# O usuário 'runner' tem permissão de sudo sem senha, configurada no Dockerfile.
echo "Iniciando o servidor web Apache..."
sudo service apache2 start

# --- Configuração do Runner ---
echo "Configurando o GitHub Actions runner..."
# --unattended: Evita prompts interativos.
# --replace: Substitui um runner existente com o mesmo nome.
# --ephemeral: O runner será removido automaticamente do GitHub após executar um único job.
#              Esta é a melhor opção para runners em contêineres.
./config.sh --url "${REPO_URL}" --token "${RUNNER_TOKEN}" --name "${RUNNER_NAME}" --unattended --replace --ephemeral

# --- Função de Limpeza ---
# Esta função é chamada quando o script recebe um sinal de parada (SIGTERM ou SIGINT).
# É crucial para garantir que o runner seja desregistrado do GitHub quando o contêiner parar.
cleanup() {
    echo "Sinal de parada recebido. Desregistrando o runner..."
    ./config.sh remove --token "${RUNNER_TOKEN}"
    echo "Runner desregistrado."
}

# --- Captura de Sinais ---
# Captura os sinais SIGINT e SIGTERM para chamar a função de limpeza.
trap 'cleanup; exit 130' INT
trap 'cleanup; exit 143' TERM

# --- Inicia o Runner ---
echo "Iniciando o runner..."
# Inicia o processo do runner e aguarda sua finalização.
./run.sh & wait $!
