# Best Practices - Ansible Development

This file contains best practices and guidelines for this Ansible project. These practices should be followed when making changes or additions to the codebase.

## General Ansible Best Practices

### Playbook Structure
- Keep playbooks focused on a single purpose
- Use meaningful task names that describe what the task does
- Group related tasks with comments for clarity
- Use handlers for service restarts and reloads

### Variables and Configuration
- Define all versions and configurable values in the `vars` section
- Use descriptive variable names
- Centralize configuration to make updates easier
- Use dynamic variables (like `lookup('env', 'HOME')`) when appropriate

### Error Handling and Validation
- Include validation tasks after each major installation
- Use `assert` tasks to verify installations were successful
- Add meaningful error messages in assertions
- Use `failed_when` and `ignore_errors` appropriately
- Test for command existence before running verification

### Idempotency
- Ensure tasks can be run multiple times safely
- Use `creates` parameter for file operations when applicable
- Check if software is already installed before downloading/installing
- Use `changed_when` to control when tasks report changes

### Security and User Management
- Configure services to work without sudo when possible
- Set appropriate file permissions and ownership
- Use `become_user` for user-specific configurations
- Validate group memberships and permissions

### Performance and Efficiency
- Use package managers' update_cache efficiently
- Download files only when necessary (check if already exists)
- Clean up temporary files after installation
- Use checksums for downloaded files when available

## Project-Specific Guidelines

### Adding New Development Tools
1. Add version variable to the `vars` section
2. Create installation tasks with existence checks
3. Add comprehensive validation tasks
4. Include desktop entries for GUI applications
5. Add cleanup tasks for temporary files
6. Update the final installation report

### Tool Configuration
- Create symlinks in `/usr/local/bin` for command-line tools
- Add PATH configurations to the Zsh setup section
- Include useful aliases and functions for new tools
- Configure autocompletion when available

### Documentation
- Update this file when adding new practices
- Include clear comments in the playbook for complex sections
- Maintain the installation report template with new tools
- Document any manual steps required after installation

## Code Quality Standards

### Task Organization
- Group related tasks with clear section headers
- Use consistent indentation and formatting
- Keep task names under 80 characters when possible
- Use YAML lists for multiple items instead of single strings

### Validation Patterns
```yaml
# Good: Comprehensive validation
- name: Verify tool installation
  command: tool --version
  register: tool_version_check
  changed_when: false

- name: Validate tool version
  assert:
    that:
      - tool_version_check.rc == 0
      - expected_version in tool_version_check.stdout
    fail_msg: "Tool installation failed"
    success_msg: "Tool installed successfully"
```

### Error Messages
- Provide clear, actionable error messages
- Include version numbers in error messages
- Suggest next steps when installation fails
- Use consistent message formatting

## Maintenance Guidelines

### Regular Updates
- Review and update tool versions quarterly
- Test playbook in clean environment before committing changes
- Verify all validations still work after version updates
- Update documentation when changing significant functionality

### Testing
- Test on clean Ubuntu systems before deploying
- Verify idempotency by running playbook multiple times
- Test both fresh installations and updates
- Validate that all reported tools actually work

---

## Project-Specific Requirements

### Scope of Work
**CRITICAL**: Do exactly what is requested - nothing more, nothing less.
- Follow the user's specific instructions precisely
- Do not add extra features or improvements unless explicitly asked
- Do not create additional files or documentation unless requested
- Stick to the exact scope of the task provided

---

**Note**: Add your additional specific best practices below this line. They will be automatically considered in future development work.