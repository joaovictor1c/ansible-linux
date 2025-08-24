#!/bin/bash

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Função para logging
log_info() {
    echo -e "${BLUE}ℹ${NC} $1"
}

log_success() {
    echo -e "${GREEN}✅${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

log_error() {
    echo -e "${RED}❌${NC} $1"
}

# Função para mostrar ajuda
show_help() {
    echo "🚀 Script de configuração do ambiente de desenvolvimento"
    echo ""
    echo "Uso: ./run.sh [OPÇÕES] [TAGS]"
    echo ""
    echo "OPÇÕES:"
    echo "  -h, --help              Mostra esta ajuda"
    echo "  -c, --check             Executa em modo check (dry-run)"
    echo "  -v, --verbose           Saída detalhada"
    echo "  --setup                 Configura ambiente inicial (instala Ansible)"
    echo "  --list-tags             Lista todas as tags disponíveis"
    echo ""
    echo "TAGS disponíveis:"
    echo "  all                     Executa tudo (padrão)"
    echo "  base-packages           Pacotes base do sistema"
    echo "  nodejs                  Node.js e npm"
    echo "  java                    OpenJDK"
    echo "  maven                   Apache Maven"
    echo "  docker                  Docker e Docker Compose"
    echo "  helm                    Helm (gerenciador de pacotes k8s)"
    echo "  aws-cli                 AWS CLI"
    echo "  kubectl                 Kubectl (cliente Kubernetes)"
    echo "  kind                    Kind (Kubernetes in Docker)"
    echo "  openlens                OpenLens (GUI para Kubernetes)"
    echo "  intellij                IntelliJ IDEA"
    echo "  postman                 Postman"
    echo "  vscode                  Visual Studio Code"
    echo "  zsh                     Zsh + Oh My Zsh"
    echo "  cleanup                 Limpeza do sistema"
    echo "  report                  Gerar relatório final"
    echo ""
    echo "Exemplos:"
    echo "  ./run.sh                          # Instala tudo"
    echo "  ./run.sh docker nodejs            # Instala apenas Docker e Node.js"
    echo "  ./run.sh --check java maven       # Verifica instalação do Java e Maven"
    echo "  ./run.sh --verbose --setup        # Configura ambiente com saída detalhada"
}

# Função para verificar dependências
check_dependencies() {
    log_info "Verificando dependências..."
    
    # Verificar se está no Ubuntu/Debian
    if ! command -v apt &> /dev/null; then
        log_error "Este script é para sistemas baseados em Debian/Ubuntu"
        exit 1
    fi
    
    # Verificar Python
    if ! command -v python3 &> /dev/null; then
        log_error "Python3 não encontrado. Instale com: sudo apt update && sudo apt install python3 python3-pip"
        exit 1
    fi
    
    # Verificar pip
    if ! command -v pip3 &> /dev/null && ! command -v pip &> /dev/null; then
        log_error "pip não encontrado. Instale com: sudo apt install python3-pip"
        exit 1
    fi
    
    log_success "Dependências básicas verificadas"
}

# Função para validar credenciais sudo
validate_sudo() {
    log_info "Validando acesso sudo..."
    
    # Tentar usar sudo sem senha primeiro
    if sudo -n true 2>/dev/null; then
        log_success "Sudo configurado (sem senha necessária)"
        return 0
    fi
    
    # Pedir senha sudo
    log_info "Este script precisa de privilégios administrativos para:"
    echo "  • Instalar pacotes do sistema"
    echo "  • Configurar repositórios"
    echo "  • Gerenciar serviços"
    echo ""
    
    # Pedir senha e validar
    if sudo -v; then
        log_success "Credenciais sudo validadas"
        
        # Manter sessão sudo ativa durante execução
        log_info "Mantendo sessão sudo ativa..."
        # Executa em background para renovar sudo a cada 4 minutos
        (while true; do sleep 240; sudo -v; done) &
        SUDO_REFRESH_PID=$!
        
        # Cleanup quando script terminar
        trap "kill $SUDO_REFRESH_PID 2>/dev/null" EXIT
        
        return 0
    else
        log_error "Falha na autenticação sudo"
        exit 1
    fi
}

# Função para configurar ambiente inicial
setup_environment() {
    log_info "Configurando ambiente inicial..."
    
    # Validar sudo primeiro
    validate_sudo
    
    # Atualizar sistema
    log_info "Atualizando lista de pacotes..."
    sudo apt update -qq
    
    # Instalar dependências básicas
    log_info "Instalando dependências básicas..."
    sudo apt install -y python3-pip curl wget git software-properties-common apt-transport-https ca-certificates gnupg lsb-release
    
    # Instalar Ansible
    if ! command -v ansible-playbook &> /dev/null; then
        log_info "Instalando Ansible..."
        pip3 install --user ansible
        
        # Adicionar pip bin ao PATH se não estiver
        if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
            echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
            export PATH="$HOME/.local/bin:$PATH"
        fi
    else
        log_success "Ansible já está instalado"
    fi
    
    log_success "Ambiente configurado!"
}

# Função para listar tags
list_tags() {
    echo "Tags disponíveis no playbook:"
    echo ""
    grep -A1 "tags:" site.yml | grep -E "tags:|name:" | sed 's/.*tags: \[/  /' | sed 's/\]$//' | paste - - | awk '{print "  " $2 " - " substr($0, index($0,$4))}'
}

# Função para executar playbook
run_playbook() {
    local check_mode=""
    local verbose=""
    local tags=""
    
    # Processar argumentos
    while [[ $# -gt 0 ]]; do
        case $1 in
            -c|--check)
                check_mode="--check"
                shift
                ;;
            -v|--verbose)
                verbose="-v"
                shift
                ;;
            *)
                tags="$tags,$1"
                shift
                ;;
        esac
    done
    
    # Remover primeira vírgula
    tags=${tags#,}
    
    # Construir comando
    local cmd="ansible-playbook -i inventory/hosts site.yml"
    
    if [[ -n "$check_mode" ]]; then
        cmd="$cmd $check_mode"
        log_info "Executando em modo CHECK (dry-run)..."
    fi
    
    if [[ -n "$verbose" ]]; then
        cmd="$cmd $verbose"
    fi
    
    if [[ -n "$tags" && "$tags" != "all" ]]; then
        cmd="$cmd --tags $tags"
        log_info "Executando tags: $tags"
    else
        log_info "Executando playbook completo..."
    fi
    
    # Verificar se ansible-playbook existe
    if ! command -v ansible-playbook &> /dev/null; then
        log_error "Ansible não encontrado! Execute: ./run.sh --setup"
        exit 1
    fi
    
    # Executar comando
    log_info "Comando: $cmd"
    echo ""
    
    if eval $cmd; then
        echo ""
        log_success "Playbook executado com sucesso! 🎉"
        
        if [[ -z "$check_mode" ]]; then
            echo ""
            log_info "📋 Relatório completo salvo em: /tmp/dev-environment-report.txt"
            log_warning "🔄 IMPORTANTE: Faça logout/login para aplicar todas as configurações!"
            
            # Mostrar próximos passos
            echo ""
            echo "🚀 Próximos passos:"
            echo "  1. logout/login para aplicar configurações"
            echo "  2. aws configure (se instalou AWS CLI)"
            echo "  3. docker run hello-world (testar Docker)"
            echo "  4. kind create cluster --name dev (criar cluster k8s)"
        fi
    else
        log_error "Erro na execução do playbook!"
        exit 1
    fi
}

# Função principal
main() {
    echo "🚀 Configurador de Ambiente de Desenvolvimento"
    echo "=============================================="
    echo ""
    
    # Processar argumentos
    while [[ $# -gt 0 ]]; do
        case $1 in
            -h|--help)
                show_help
                exit 0
                ;;
            --setup)
                setup_environment
                exit 0
                ;;
            --list-tags)
                list_tags
                exit 0
                ;;
            -c|--check|-v|--verbose)
                break  # Deixa para run_playbook processar
                ;;
            *)
                break  # Tags ou outros argumentos
                ;;
        esac
        shift
    done
    
    # Se chegou até aqui, executa o playbook
    check_dependencies
    validate_sudo  # Validar sudo antes de executar playbook
    run_playbook "$@"
}

# Executar apenas se chamado diretamente
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi