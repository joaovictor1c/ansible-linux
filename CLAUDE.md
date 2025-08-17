# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

This repository contains an Ansible playbook for setting up a complete development environment on Ubuntu systems. The main component is `dev_setup.yml`, which automates the installation and configuration of essential development tools.

## Primary Commands

### Running the Playbook
```bash
ansible-playbook dev_setup.yml
```

### Testing and Validation
The playbook includes built-in validation tasks that verify each component installation. All validations are automatically run during playbook execution.

## Architecture and Structure

### Main Components
- **dev_setup.yml**: Single comprehensive playbook that installs and configures the entire development stack
- The playbook is structured in logical sections with validation tasks for each component

### Tool Stack Installed
- **Languages & Runtimes**: Java 17, Node.js 24, Maven 3.9.11
- **Containerization**: Docker CE with non-root configuration, kubectl 1.32.0, kind 0.23.0
- **Cloud Tools**: AWS CLI v2
- **IDEs & Editors**: IntelliJ IDEA Community 2024.2.3, VSCode, Postman
- **Monitoring**: OpenLens 6.5.2-366
- **Shell Environment**: Zsh with Oh My Zsh, plugins, and productivity aliases

### Key Features
- **Validation-Heavy**: Each installation step includes verification tasks with detailed assertions
- **User Configuration**: Automatically sets up non-root Docker access and Zsh as default shell
- **Environment Setup**: Configures PATH variables, aliases, and shell functions for productivity
- **Cleanup**: Includes cleanup tasks for temporary files
- **Reporting**: Generates detailed installation report at `/tmp/dev-setup-report.txt`

### Variables Configuration
Key versions and paths are defined in the `vars` section at the top of the playbook:
- All tool versions are centralized for easy updates
- User home and current user variables are dynamically detected
- Uses `become: true` for system-level installations with appropriate user switches for user-specific configurations

### Error Handling
- Uses `assert` tasks extensively for validation
- Includes `failed_when` and `ignore_errors` where appropriate
- Handlers for service restarts (Docker)
- Conditional installations to avoid redundant operations

## Development Notes

### Best Practices
**IMPORTANT**: Always refer to `BEST_PRACTICES.md` for comprehensive guidelines and standards. This file contains project-specific practices, code quality standards, and maintenance guidelines that must be followed.

### Modifying Tool Versions
Update the `vars` section in `dev_setup.yml` to change software versions. Each tool has validation that checks for the expected version.

### Adding New Tools
Follow the existing pattern:
1. Add version variable to `vars` section
2. Create installation tasks with appropriate conditions
3. Add validation tasks with assertions
4. Include cleanup in the final cleanup task
5. Update the final report generation

### Testing Changes
Run the playbook in a clean Ubuntu environment to ensure all components install correctly. The playbook is idempotent and can be run multiple times safely.