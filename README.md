# Ansible Development Environment Setup

Este projeto automatiza a configuração completa de um ambiente de desenvolvimento no Ubuntu usando Ansible. A estrutura é organizada por responsabilidades, seguindo as melhores práticas do Ansible.

## 📁 Estrutura do Projeto

```
ansible/
├── playbooks/              # Playbooks principais
│   ├── dev-setup.yml       # Playbook principal do ambiente dev
│   └── site.yml            # Master playbook
├── roles/                  # Roles organizadas por responsabilidade
│   ├── base-packages/      # Pacotes base do sistema (curl, git, etc.)
│   ├── java-maven/         # Instalação e configuração Java + Maven
│   ├── nodejs/             # Instalação e configuração Node.js + npm
│   ├── docker/             # Docker com configuração não-root
│   ├── kubernetes-tools/   # kubectl, kind, OpenLens
│   ├── aws-cli/            # AWS CLI v2
│   ├── development-ides/   # IntelliJ IDEA, Postman, VSCode
│   └── shell-environment/  # Zsh + Oh My Zsh + plugins
├── group_vars/             # Variáveis globais
│   └── all.yml             # Configurações centralizadas
├── host_vars/              # Variáveis específicas por host
├── inventory/              # Inventários
│   └── localhost.yml       # Configuração para localhost
├── tasks/                  # Tasks compartilhadas
│   └── generate_report.yml # Geração do relatório final
├── BEST_PRACTICES.md       # Diretrizes e boas práticas
├── CLAUDE.md              # Documentação para Claude Code
└── README.md              # Este arquivo
```

## 🏗️ Arquitetura

### Organização por Responsabilidades

Cada role tem uma responsabilidade específica e bem definida:

- **base-packages**: Instala dependências básicas necessárias para outras roles
- **java-maven**: Configura ambiente Java com Maven para desenvolvimento
- **nodejs**: Instala Node.js e npm para desenvolvimento frontend/backend
- **docker**: Configura Docker com acesso sem sudo para containerização
- **kubernetes-tools**: Instala ferramentas para desenvolvimento Kubernetes
- **aws-cli**: Instala AWS CLI para integração com serviços AWS
- **development-ides**: Instala IDEs e ferramentas de desenvolvimento
- **shell-environment**: Configura shell produtivo com Zsh e Oh My Zsh

### Dependências entre Roles

```mermaid
graph TD
    A[base-packages] --> B[java-maven]
    A --> C[nodejs]
    A --> D[docker]
    A --> E[aws-cli]
    A --> F[development-ides]
    A --> G[shell-environment]
    D --> H[kubernetes-tools]
```

### Estrutura de uma Role

Cada role segue a estrutura padrão do Ansible:

```
role-name/
├── tasks/
│   └── main.yml          # Tarefas principais
├── handlers/
│   └── main.yml          # Handlers (quando necessário)
├── vars/
│   └── main.yml          # Variáveis específicas
├── defaults/
│   └── main.yml          # Valores padrão
├── files/                # Arquivos estáticos
├── templates/            # Templates Jinja2
└── meta/
    └── main.yml          # Metadados e dependências
```

#### 📂 Detalhamento dos Diretórios

**`tasks/`** - Tarefas Principais
- Contém as tarefas que a role executará
- `main.yml` é o ponto de entrada principal
- Pode incluir outros arquivos YAML para organização
- Define a lógica de instalação, configuração e validação

**`defaults/`** - Valores Padrão
- Define variáveis com valores padrão para a role
- Menor prioridade na hierarquia de variáveis do Ansible
- Pode ser sobrescrito por `vars/`, `group_vars/` ou `host_vars/`
- Ideal para configurações que podem ser customizadas pelo usuário

**`vars/`** - Variáveis Específicas
- Variáveis com alta prioridade, difíceis de sobrescrever
- Usadas para valores que não devem ser alterados pelo usuário
- Configurações internas da role
- Caminhos fixos, URLs de download, etc.

**`files/`** - Arquivos Estáticos
- Arquivos copiados "como estão" para o host de destino
- Scripts, binários, arquivos de configuração estáticos
- Usados com o módulo `copy` do Ansible
- Não passam por processamento de templates

**`templates/`** - Templates Jinja2
- Arquivos que passam por processamento de template
- Permitem uso de variáveis e lógica condicional
- Extensão `.j2` (Jinja2)
- Usados com o módulo `template` do Ansible
- Ideais para arquivos de configuração dinâmicos

**`handlers/`** - Manipuladores de Eventos
- Tarefas executadas apenas quando notificadas
- Executadas no final do playbook, uma única vez
- Comumente usadas para reiniciar serviços
- Acionadas por `notify:` nas tasks

**`meta/`** - Metadados e Dependências
- Informações sobre a role (autor, descrição, licença)
- Dependências de outras roles
- Versões suportadas de sistemas operacionais
- Tags e categorias da role

## 🚀 Como Executar

### Pré-requisitos

```bash
sudo apt update
sudo apt install ansible
```

### Execução Completa

```bash
# Navegar para o diretório do projeto
cd /path/to/ansible

# Executar o playbook completo
ansible-playbook -i inventory/localhost.yml playbooks/dev-setup.yml

# Ou usar o master playbook
ansible-playbook -i inventory/localhost.yml playbooks/site.yml
```

### Verificar Sintaxe

```bash
# Verificar sintaxe do playbook
ansible-playbook --syntax-check -i inventory/localhost.yml playbooks/dev-setup.yml

# Executar em modo dry-run
ansible-playbook --check -i inventory/localhost.yml playbooks/dev-setup.yml
```

## 🎯 Execução Parcial

### Por Roles Específicas

```bash
# Executar apenas uma role específica
ansible-playbook -i inventory/localhost.yml playbooks/dev-setup.yml --tags "docker"

# Executar múltiplas roles
ansible-playbook -i inventory/localhost.yml playbooks/dev-setup.yml --tags "docker,kubernetes-tools"

# Pular roles específicas
ansible-playbook -i inventory/localhost.yml playbooks/dev-setup.yml --skip-tags "development-ides"
```

### Tags Disponíveis

Cada role pode ser executada individualmente usando tags:

| Tag | Descrição | Componentes |
|-----|-----------|-------------|
| `base` | Pacotes básicos | curl, wget, git, jq |
| `java` | Ambiente Java | OpenJDK 17, Maven |
| `nodejs` | Ambiente Node.js | Node.js 24, npm |
| `docker` | Containerização | Docker CE, configuração não-root |
| `kubernetes` | Ferramentas K8s | kubectl, kind, OpenLens |
| `aws` | Ferramentas AWS | AWS CLI v2 |
| `ides` | IDEs e editores | IntelliJ, VSCode, Postman |
| `shell` | Ambiente shell | Zsh, Oh My Zsh, plugins |

### Exemplos de Uso

```bash
# Instalar apenas Docker e Kubernetes
ansible-playbook -i inventory/localhost.yml playbooks/dev-setup.yml --tags "docker,kubernetes"

# Instalar tudo exceto IDEs (para servidores)
ansible-playbook -i inventory/localhost.yml playbooks/dev-setup.yml --skip-tags "ides"

# Configurar apenas o ambiente de desenvolvimento básico
ansible-playbook -i inventory/localhost.yml playbooks/dev-setup.yml --tags "base,java,nodejs,docker"

# Configurar apenas o shell
ansible-playbook -i inventory/localhost.yml playbooks/dev-setup.yml --tags "shell"
```

## ⚙️ Configuração

### Variáveis Centralizadas

Edite `group_vars/all.yml` para personalizar versões:

```yaml
# Versões das ferramentas
java_version: "17"
maven_version: "3.9.11"
node_version: "24"
kubectl_version: "1.32.0"
kind_version: "0.23.0"
openlens_version: "6.5.2-366"
intellij_version: "2024.2.3"
```

### Configurações Específicas por Host

Crie arquivos em `host_vars/` para configurações específicas:

```bash
# host_vars/localhost.yml
java_version: "21"  # Sobrescreve a versão padrão
```

### Configurações de Usuário

O playbook detecta automaticamente o usuário atual e diretório home:

```yaml
current_user: "{{ lookup('env', 'USER') }}"
user_home: "{{ lookup('env', 'HOME') }}"
```

## 🔧 Customização

### Adicionando Nova Role

1. Criar estrutura da role:
```bash
mkdir -p roles/nova-role/{tasks,handlers,vars,defaults,files,templates,meta}
```

2. Implementar `tasks/main.yml` com validações

3. Adicionar dependências em `meta/main.yml`

4. Incluir no playbook principal

5. Adicionar tags apropriadas

### Modificando Versões

1. Editar `group_vars/all.yml`
2. Testar em ambiente isolado
3. Verificar validações nas roles afetadas

## 📊 Monitoramento e Logs

### Relatório de Instalação

Após a execução, um relatório detalhado é gerado em:
```
/tmp/dev-setup-report.txt
```

### Modo Verbose

```bash
# Execução com logs detalhados
ansible-playbook -vvv -i inventory/localhost.yml playbooks/dev-setup.yml

# Logs apenas de tarefas específicas
ansible-playbook -v -i inventory/localhost.yml playbooks/dev-setup.yml --tags "docker"
```

## 🧪 Testes e Validação

### Validação Automática

Cada role inclui validações automáticas que verificam:
- Instalação bem-sucedida
- Versões corretas
- Configurações aplicadas
- Funcionalidade básica

### Testes Manuais

```bash
# Testar Docker sem sudo
docker run hello-world

# Verificar versões instaladas
java -version
mvn -version
node --version
kubectl version --client
kind version

# Testar shell
echo $SHELL  # Deve mostrar /usr/bin/zsh
```

## 🔄 Manutenção

### Atualizações

```bash
# Atualizar apenas versões específicas
ansible-playbook -i inventory/localhost.yml playbooks/dev-setup.yml --tags "java" -e "java_version=21"

# Reinstalar componente específico
ansible-playbook -i inventory/localhost.yml playbooks/dev-setup.yml --tags "docker" --extra-vars "force_reinstall=true"
```

### Limpeza

```bash
# Remover arquivos temporários
ansible-playbook -i inventory/localhost.yml playbooks/cleanup.yml
```

## 📚 Recursos Adicionais

- **BEST_PRACTICES.md**: Diretrizes de desenvolvimento e boas práticas
- **CLAUDE.md**: Documentação específica para Claude Code
- **Logs de execução**: `/tmp/dev-setup-report.txt`

## 🤝 Contribuição

1. Siga as diretrizes em `BEST_PRACTICES.md`
2. Teste em ambiente isolado
3. Inclua validações apropriadas
4. Documente mudanças no README

## ⚠️ Importantes

- **Logout/Login**: Necessário após instalação para aplicar configurações de grupo
- **Sudo**: O playbook requer privilégios de administrador
- **Ubuntu**: Testado em Ubuntu 20.04+ (Focal, Jammy)
- **Idempotência**: Seguro executar múltiplas vezes

## 🆘 Solução de Problemas

### Problemas Comuns

1. **Docker sem sudo não funciona**:
   ```bash
   # Fazer logout/login ou executar:
   newgrp docker
   ```

2. **Zsh não é shell padrão**:
   ```bash
   chsh -s /usr/bin/zsh
   ```

3. **Variáveis de ambiente não carregadas**:
   ```bash
   source ~/.zshrc
   # ou logout/login
   ```

### Debugging

```bash
# Executar com máximo de verbosidade
ansible-playbook -vvvv -i inventory/localhost.yml playbooks/dev-setup.yml

# Verificar configuração específica
ansible-playbook -i inventory/localhost.yml playbooks/dev-setup.yml --tags "docker" --check
```