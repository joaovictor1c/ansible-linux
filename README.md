# Ansible Development Environment Setup

Este projeto Ansible configura um ambiente completo de desenvolvimento com todas as ferramentas essenciais para desenvolvimento Java, Node.js, Docker, Kubernetes e outras tecnologias.

## 🛠️ Ferramentas Instaladas

- **Java 17** com JAVA_HOME configurado
- **Maven 3.9.11** com PATH configurado
- **Node.js 24** com npm
- **Docker CE** com configuração sem sudo
- **AWS CLI v2**
- **kubectl 1.32.0**
- **kind 0.23.0** (Kubernetes in Docker)
- **OpenLens 6.5.2** (Interface gráfica para Kubernetes)
- **IntelliJ IDEA Community 2024.2.3**
- **Postman** (ferramenta de API)
- **Visual Studio Code**
- **Zsh + Oh My Zsh** com plugins e configurações

## 📁 Estrutura do Projeto

```
ansible/
├── site.yml              # Playbook principal
├── ansible.cfg           # Configurações do Ansible
├── .env.example          # Exemplo de variáveis de ambiente
├── .gitignore            # Arquivos a ignorar no git
├── inventory/
│   └── hosts             # Inventário de hosts
├── vars/
│   └── main.yml          # Variáveis do projeto
└── tasks/
    ├── base-packages.yml # Instalação de pacotes base
    ├── nodejs.yml        # Instalação do Node.js
    ├── java.yml          # Instalação do Java
    ├── maven.yml         # Instalação do Maven
    ├── docker.yml        # Instalação e configuração do Docker
    ├── aws-cli.yml       # Instalação do AWS CLI
    ├── kubectl.yml       # Instalação do kubectl
    ├── kind.yml          # Instalação do kind
    ├── openlens.yml      # Instalação do OpenLens
    ├── intellij.yml      # Instalação do IntelliJ IDEA
    ├── postman.yml       # Instalação do Postman
    ├── vscode.yml        # Instalação do VS Code
    ├── zsh.yml           # Configuração do Zsh
    ├── cleanup.yml       # Limpeza de arquivos temporários
    └── report.yml        # Geração de relatório final
```

## 🚀 Como Executar

### Método Simples (Recomendado) ⚡

**Execute tudo automaticamente:**
```bash
./run.sh --setup    # Primeira execução (configura Ansible)
./run.sh            # Instala todo o ambiente
```

### Opções do Script run.sh

**Configuração inicial:**
```bash
./run.sh --setup              # Instala Ansible e configura ambiente
./run.sh --help               # Mostra ajuda completa
./run.sh --list-tags          # Lista todas as ferramentas disponíveis
```

**Instalação completa:**
```bash
./run.sh                      # Instala todas as ferramentas
./run.sh --check              # Verifica o que seria instalado (dry-run)
./run.sh --verbose            # Instalação com saída detalhada
```

**Instalação seletiva por ferramentas:**
```bash
./run.sh docker               # Instala apenas Docker
./run.sh nodejs java          # Instala Node.js e Java
./run.sh --check docker       # Verifica instalação do Docker
```

**Tags/ferramentas disponíveis:**
- `base-packages` - Pacotes base do sistema
- `nodejs` - Node.js e npm
- `java` - OpenJDK 17
- `maven` - Apache Maven
- `docker` - Docker e Docker Compose
- `helm` - Helm (Kubernetes package manager)
- `aws-cli` - AWS Command Line Interface
- `kubectl` - Cliente Kubernetes
- `kind` - Kubernetes in Docker
- `openlens` - Interface gráfica para Kubernetes
- `intellij` - IntelliJ IDEA Community
- `postman` - Ferramenta de testes de API
- `vscode` - Visual Studio Code
- `zsh` - Zsh + Oh My Zsh com plugins
- `cleanup` - Limpeza de arquivos temporários
- `report` - Gerar relatório de instalação

### Método Manual (Avançado)

**Pré-requisitos:**
```bash
sudo apt update
sudo apt install python3-pip ansible
```

**Execução direta:**
```bash
ansible-playbook -i inventory/hosts site.yml              # Tudo
ansible-playbook -i inventory/hosts site.yml --tags docker # Apenas Docker
ansible-playbook -i inventory/hosts site.yml --check      # Dry-run
```

## ⚙️ Configuração

### Personalizando Versões

Edite o arquivo `vars/main.yml` para alterar as versões dos softwares:

```yaml
maven_version: "3.9.11"
java_version: "17"
node_version: "24"
kubectl_version: "1.32.0"
# ... outras versões
```

### Ambiente Corporativo

Para ambientes corporativos com proxy ou URLs internas, configure o arquivo `.env`:

```bash
# Configurações de proxy
HTTP_PROXY=http://proxy.empresa.com:8080
HTTPS_PROXY=https://proxy.empresa.com:8080
NO_PROXY=localhost,127.0.0.1,.local

# URLs personalizadas
MAVEN_URL=https://nexus.empresa.com/maven
AWS_CLI_URL=https://artifacts.empresa.com/awscli.zip
```

## 📊 Após a Instalação

O script `run.sh` cuida de tudo automaticamente, mas aqui estão os próximos passos:

### 1. Logout e Login 🔄
**IMPORTANTE:** Faça logout e login para aplicar todas as configurações:
```bash
# O script mostrará este aviso ao final
logout  # ou Ctrl+D
# Faça login novamente
```

### 2. Verificar Instalação ✅
```bash
# O script já gera um relatório, mas você pode testar:
java -version
mvn -version
node --version
docker run hello-world  # Deve funcionar sem sudo
aws --version
kubectl version --client
kind version
helm version
code --version
echo $SHELL  # Deve mostrar /usr/bin/zsh
```

### 3. Ver Relatório Completo 📋
```bash
cat /tmp/dev-environment-report.txt  # Relatório detalhado
```

### 4. Próximos Passos Sugeridos 🚀
```bash
# Configurar AWS (se necessário)
aws configure

# Criar cluster Kubernetes local
kind create cluster --name dev

# Testar Docker
docker run hello-world

# Verificar configurações Zsh
echo $SHELL && which zsh
```

## 🛡️ Características de Idempotência

Este projeto segue os princípios de idempotência do Ansible:

- ✅ **Verifica antes de instalar** - não reinstala se já estiver presente
- ✅ **Usa `creates` e `stat`** - evita downloads/extrações desnecessárias
- ✅ **Configurações condicionais** - só aplica se necessário
- ✅ **Handlers inteligentes** - reinicia serviços apenas quando alterados

Você pode executar o playbook múltiplas vezes com segurança.

## 🔧 Aliases e Funções Disponíveis

Após a instalação, os seguintes aliases estarão disponíveis no Zsh:

```bash
# Aliases básicos
k='kubectl'
d='docker'
dc='docker-compose'
dps='docker ps'
dpsa='docker ps -a'
di='docker images'

# Funções Docker
dsh <container>  # Abre shell no container
dstop           # Para todos os containers
drmv            # Remove todos os containers parados
```

## 🐛 Solução de Problemas

### Problemas com o Script run.sh

**Erro: "Ansible não encontrado"**
```bash
./run.sh --setup    # Instala automaticamente
```

**Erro de permissão sudo**
```bash
# O script configura automaticamente, mas se necessário:
sudo visudo  # Adicionar: usuario ALL=(ALL) NOPASSWD: ALL
```

**Script não executável**
```bash
chmod +x run.sh
```

### Problemas após Instalação

**Docker não funciona sem sudo**
```bash
# O script já configura, mas verifique:
groups | grep docker
# Se não estiver no grupo: logout/login
```

**Zsh não é o shell padrão**
```bash
echo $SHELL
# Se não for /usr/bin/zsh: logout/login
```

**Ferramentas não encontradas no PATH**
```bash
# Logout/login para aplicar variáveis de ambiente
# Ou execute: source ~/.zshrc
```

### Problemas de Rede/Proxy
Configure o arquivo `.env` com suas configurações de proxy:
```bash
cp .env.example .env
# Edite .env com suas configurações
```

## 📝 Logs

- **Log do Ansible:** `/tmp/ansible.log`
- **Relatório de instalação:** `/tmp/dev-environment-report.txt`

## 🤝 Contribuição

Para adicionar novas ferramentas:

1. Crie um novo arquivo em `tasks/nova-ferramenta.yml`
2. Adicione as variáveis necessárias em `vars/main.yml`
3. Inclua a task no `site.yml`
4. Teste a idempotência executando duas vezes

---

**Projeto criado para configurar rapidamente um ambiente de desenvolvimento completo e padronizado.**