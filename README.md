# Ansible Role: Basic System Configuration

This Ansible role provides comprehensive system configuration for Debian and RedHat based distributions. It handles user management, package installation, security configuration, system settings, and more.

## Supported Platforms

- **Debian/Ubuntu**: 18.04, 20.04, 22.04, 24.04
- **RedHat/CentOS**: 7, 8, 9

## Features

### 🔐 User Management
- Create users with sudo privileges or standard users
- SSH key management with multiple keys per user
- Password or key-based authentication
- Custom shell and group assignments
- Granular sudo permissions (specific commands)
- User removal with automatic group cleanup

### 📦 Package Management
- Automatic installation of essential packages per distribution
- Extra package installation across all distributions
- Python package management (pip/pipx based on distribution)
- Distribution-specific package handling

### 🛡️ Security Configuration
- SSH server hardening with configurable parameters
- Unattended upgrades setup (Ubuntu)
- System kernel parameter configuration (sysctl)
- Secure defaults for authentication and access

### 🌐 System Configuration
- Hostname and FQDN management
- Timezone and locale configuration
- Mail system setup with configurable MTA
- Message of the Day (MOTD) customization
- Journald logging configuration

### 🖥️ System Tools
- Bash environment configuration
- System monitoring tools installation
- Development tools and utilities
- Network diagnostic tools

## Requirements

- Ansible >= 2.9
- Python 3 on target hosts
- Sudo privileges on target hosts

## Installation

### From Git Repository
```yaml
# requirements.yml
- name: basic
  src: https://github.com/yourusername/ansible-role-basic.git
  version: main
```

```bash
ansible-galaxy install -r requirements.yml
```

### Direct Installation
```bash
ansible-galaxy install git+https://github.com/yourusername/ansible-role-basic.git,main
```

## Quick Start

### Basic Playbook
```yaml
---
- hosts: servers
  become: yes
  roles:
    - role: basic
      basic_hostname: "webserver01"
      basic_fully_qualified_domain_name: "webserver01.example.com"
      basic_sudo_users:
        - user: admin
          password: "$6$rounds=4096$salt$hashedpassword"
          authorized_keys:
            - "ssh-rsa AAAAB3NzaC1yc2EAAAADAQAB... user@example.com"
```

## Role Variables

### User Management

#### Sudo Users
```yaml
basic_sudo_users:
  - user: "admin"                          # Required: username
    password: "$6$salt$hash"               # Optional: password hash
    shell: "/bin/bash"                     # Optional: login shell
    groups: ["docker", "dev"]              # Optional: additional groups
    authorized_keys:                       # Optional: SSH public keys
      - "ssh-rsa AAAAB3NzaC1yc2E..."
      - "ssh-ed25519 AAAAC3NzaC1l..."
    allow_password_auth: true              # Optional: allow SSH password auth
    create_home: true                      # Optional: create home directory
    home: "/custom/path"                   # Optional: custom home path
    comment: "System Administrator"        # Optional: user description
    exclusive_ssh_keys: true               # Optional: replace existing keys
    sudo_commands:                         # Optional: specific sudo commands
      - "/bin/systemctl restart nginx"
      - "/usr/bin/docker"
    sudo_nopasswd: true                    # Optional: sudo without password
```

#### Standard Users
```yaml
basic_standard_users:
  - user: "developer"
    authorized_keys:
      - "ssh-rsa AAAAB3NzaC1yc2E..."
    sudo_commands:                         # Can have specific sudo permissions
      - "/bin/systemctl status *"
      - "/usr/bin/tail /var/log/*"
```

#### User Removal
```yaml
basic_to_remove_users:
  - "olduser"
  - "tempuser"
```

#### Global User Settings
```yaml
basic_passwordless_sudo: false             # Allow sudo group passwordless access
```

### Package Management

```yaml
basic_extra_packages:                      # Extra packages to install
  - "vim"
  - "htop"
  - "git"

basic_pip_packages:                        # Python packages via pip/pipx
  - "speedtest-cli"
  - "bpytop"
  - "ansible-lint"
```

### System Configuration

#### Hostname and Network
```yaml
basic_hostname: "server01"                 # System hostname
basic_fully_qualified_domain_name: "server01.example.com"  # FQDN
basic_hosts_unsafe_writes: false           # For mounted /etc/hosts
```

#### Time and Locale
```yaml
basic_time_zone: "Europe/Paris"            # System timezone
basic_locale: "en_US.UTF-8"               # Primary locale
basic_locale_list:                        # Additional locales
  - "fr_FR.UTF-8"
  - "es_ES.UTF-8"
```

#### Mail Configuration
```yaml
basic_install_mail_packages: true         # Install MTA
basic_mail_packages: ["postfix"]          # MTA packages
basic_mail_service: "postfix"             # Service name
basic_redirect_root_mail: "admin@example.com"  # Root mail redirect
basic_mail_name: "{{ basic_fully_qualified_domain_name }}"  # Mail domain

basic_mail_configs:                       # Advanced MTA config
  - path: "/etc/postfix/main.cf"
    regexp: "^relayhost ="
    line: "relayhost = [smtp.example.com]:587"
```

### Security Configuration

#### SSH Server
```yaml
basic_ssh_password_authentication: "no"   # Password auth
basic_ssh_permit_root_login: "no"         # Root login
basic_ssh_allow_agent_forwarding: "yes"   # Agent forwarding
basic_ssh_allow_tcp_forwarding: "yes"     # TCP forwarding
basic_ssh_client_alive_interval: 300      # Keepalive interval
basic_ssh_client_alive_count_max: 3       # Max missed keepalives
basic_ssh_max_auth_tries: 6               # Max auth attempts

# Optional security hardening
basic_ssh_kex_algorithms: "curve25519-sha256,diffie-hellman-group-exchange-sha256"
basic_ssh_ciphers: "chacha20-poly1305@openssh.com,aes256-gcm@openssh.com"
```

#### System Parameters
```yaml
basic_sysctl_config:
  - key: "net.ipv4.ip_forward"
    value: "1"
  - key: "vm.swappiness"
    value: "10"
  - key: "fs.inotify.max_user_watches"
    value: "524288"
    state: "present"                      # Optional: present/absent
    reload: true                          # Optional: reload sysctl
    file: "/etc/sysctl.d/custom.conf"     # Optional: custom file
```

### System Information and Logging

#### Message of the Day
```yaml
basic_motd_info: |
  Welcome to {{ inventory_hostname }}
  
  System Information:
    FQDN: {{ ansible_fqdn }}
    Groups: {{ group_names | join(', ') }}
```

#### Journald Configuration
```yaml
basic_journald:
  - "Storage=persistent"
  - "SystemMaxUse=1G"
  - "RuntimeMaxUse=128M"
  - "MaxRetentionSec=1month"
```

#### Unattended Upgrades (Ubuntu only)
```yaml
basic_unattended_upgrades_origines_pattern: |
  "origin=Ubuntu,archive=${distro_codename}-security,label=Ubuntu";
```

## Usage Examples

### Complete Server Setup
```yaml
---
- hosts: webservers
  become: yes
  roles:
    - role: basic
      # System identification
      basic_hostname: "web01"
      basic_fully_qualified_domain_name: "web01.production.example.com"
      basic_time_zone: "Europe/Paris"
      
      # Users
      basic_sudo_users:
        - user: "sysadmin"
          password: "$6$rounds=4096$salt$hash"
          authorized_keys:
            - "ssh-rsa AAAAB3NzaC1yc2E... admin@workstation"
          groups: ["docker"]
          
        - user: "deploy"
          authorized_keys:
            - "ssh-rsa AAAAB3NzaC1yc2E... ci-cd@server"
          sudo_commands:
            - "/bin/systemctl restart nginx"
            - "/bin/systemctl reload nginx"
          sudo_nopasswd: true
      
      basic_standard_users:
        - user: "monitoring"
          shell: "/bin/bash"
          authorized_keys:
            - "ssh-rsa AAAAB3NzaC1yc2E... monitoring@system"
          sudo_commands:
            - "/bin/systemctl status *"
            - "/usr/bin/journalctl -n 100"
      
      # Security
      basic_ssh_password_authentication: "no"
      basic_ssh_permit_root_login: "no"
      basic_ssh_client_alive_interval: 300
      
      # System tuning
      basic_sysctl_config:
        - key: "net.core.somaxconn"
          value: "65535"
        - key: "net.ipv4.tcp_max_syn_backlog"
          value: "65535"
      
      # Additional packages
      basic_extra_packages:
        - "nginx"
        - "certbot"
        - "fail2ban"
      
      basic_pip_packages:
        - "certbot-nginx"
        - "speedtest-cli"
      
      # Mail
      basic_install_mail_packages: true
      basic_redirect_root_mail: "admin@example.com"
```

### Development Environment
```yaml
---
- hosts: dev_servers
  become: yes
  roles:
    - role: basic
      basic_hostname: "dev-{{ inventory_hostname_short }}"
      basic_time_zone: "America/New_York"
      
      basic_sudo_users:
        - user: "developer"
          authorized_keys:
            - "ssh-rsa AAAAB3NzaC1yc2E... dev@laptop"
          groups: ["docker", "dev"]
      
      basic_passwordless_sudo: true
      
      basic_extra_packages:
        - "docker.io"
        - "docker-compose"
        - "nodejs"
        - "npm"
        - "python3-venv"
      
      basic_pip_packages:
        - "docker-compose"
        - "black"
        - "flake8"
        - "pytest"
```

## Tags

You can run specific parts of the role using tags:

```bash
# Install packages only
ansible-playbook playbook.yml --tags "basic_basic_pkg"

# Configure users only
ansible-playbook playbook.yml --tags "basic_users"

# Configure SSH only
ansible-playbook playbook.yml --tags "basic_ssh"

# System configuration only
ansible-playbook playbook.yml --tags "basic_hostname,basic_basic_time"
```

Available tags:
- `basic_basic_always` - Always executed tasks
- `basic_basic_pkg` - Package installation
- `basic_basic_time` - Time and timezone configuration
- `basic_locale` - Locale configuration
- `basic_users` - User management
- `basic_ssh` - SSH configuration
- `basic_bash` - Bash environment
- `basic_hostname` - Hostname configuration
- `basic_mail` - Mail configuration
- `basic_unattended_upgrades` - Unattended upgrades (Ubuntu)
- `basic_motd` - Message of the Day
- `basic_journald` - Journald configuration
- `basic_basic_sysctl` - Kernel parameters

## Testing

This role includes comprehensive testing using Molecule with Docker.

### Prerequisites
```bash
pip install molecule molecule-docker docker
```

### Run Tests
```bash
# Test all platforms
molecule test

# Test specific platform
molecule test --scenario-name default

# Test with custom variables
molecule converge
molecule verify
```

### Supported Test Platforms
- Ubuntu 22.04, 24.04
- CentOS 7, 9

## Dependencies

This role has no external role dependencies but requires these Ansible collections:
- `ansible.builtin`
- `ansible.posix`
- `community.general`

Install with:
```bash
ansible-galaxy collection install ansible.posix community.general
```

## Compatibility

| Distribution | Version | Status |
|-------------|---------|---------|
| Ubuntu | 18.04 | ✅ Supported |
| Ubuntu | 20.04 | ✅ Supported |
| Ubuntu | 22.04 | ✅ Supported |
| Ubuntu | 24.04 | ✅ Supported |
| Debian | 10 | ✅ Supported |
| Debian | 11 | ✅ Supported |
| Debian | 12 | ✅ Supported |
| CentOS | 7 | ✅ Supported |
| CentOS | 8 | ✅ Supported |
| CentOS | 9 | ✅ Supported |
| RHEL | 7+ | ✅ Supported |
| Rocky Linux | 8+ | ✅ Supported |
| AlmaLinux | 8+ | ✅ Supported |

## Changelog

### v1.0.0
- Initial release
- Support for Debian and RedHat families
- User management with SSH keys
- Package installation and management
- System configuration (hostname, time, locale)
- Security hardening (SSH, sudo)
- Mail system configuration
- Comprehensive testing with Molecule
