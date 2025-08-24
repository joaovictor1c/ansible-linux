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

### Pré-requisitos

1. **Ansible instalado:**
   ```bash
   sudo apt update
   sudo apt install ansible
   ```

2. **Python 3 instalado** (geralmente já vem no sistema)

### Execução

1. **Clone ou baixe este projeto**

2. **Copie e configure o arquivo de ambiente (opcional):**
   ```bash
   cp .env.example .env
   # Edite .env se necessário (URLs customizadas, proxy, etc.)
   ```

3. **Configure a senha do sudo (escolha uma opção):**
   
   **Opção A - Via variável de ambiente (.env):**
   ```bash
   cp .env.example .env
   # Edite o .env e defina: ANSIBLE_BECOME_PASS=sua_senha
   source .env  # ou reinicie o terminal
   ```
   
   **Opção B - Via variável de ambiente direta:**
   ```bash
   export ANSIBLE_BECOME_PASS=sua_senha
   ```
   
   **Opção C - Via parâmetro do comando:**
   ```bash
   ansible-playbook site.yml --ask-become-pass
   ```

4. **Execute o playbook:**
   
   **Opção A - Usando o script helper (recomendado):**
   ```bash
   ./run.sh
   ```
   
   **Opção B - Comando direto:**
   ```bash
   ansible-playbook site.yml
   ```

5. **Ou execute com verificação prévia:**
   ```bash
   ansible-playbook site.yml --check  # Dry-run
   ansible-playbook site.yml          # Execução real
   ```

### Opções de Execução

- **Executar apenas tarefas específicas:**
  ```bash
  ansible-playbook site.yml --tags "java,maven"
  ```

- **Pular tarefas específicas:**
  ```bash
  ansible-playbook site.yml --skip-tags "docker,zsh"
  ```

- **Modo verboso:**
  ```bash
  ansible-playbook site.yml -v    # Verboso
  ansible-playbook site.yml -vvv  # Muito verboso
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

### 1. Logout e Login
**IMPORTANTE:** Faça logout e login para aplicar todas as configurações, especialmente:
- Grupo docker para uso sem sudo
- Shell padrão Zsh
- Variáveis de ambiente

### 2. Verificar Instalação
Execute os comandos de teste:
```bash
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

### 3. Próximos Passos
- **Configurar AWS:** `aws configure`
- **Testar Kubernetes:** `kind create cluster --name dev`
- **Ver relatório completo:** `cat /tmp/dev-environment-report.txt`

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

### Docker não funciona sem sudo
```bash
# Verifique se está no grupo docker
groups | grep docker

# Se não estiver, execute:
sudo usermod -aG docker $USER
# Faça logout/login
```

### Zsh não é o shell padrão
```bash
# Verificar shell atual
echo $SHELL

# Se não for /usr/bin/zsh, execute:
chsh -s /usr/bin/zsh
# Faça logout/login
```

### Problemas de rede/proxy
Configure o arquivo `.env` com suas configurações de proxy e URLs personalizadas.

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