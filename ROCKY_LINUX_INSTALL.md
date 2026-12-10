# Zentyal Installation on Rocky Linux

This guide explains how to install Zentyal on Rocky Linux 8 or 9.

## Overview

Zentyal is primarily designed for Debian/Ubuntu systems. This installation script adapts Zentyal for Rocky Linux by:

1. Installing all required dependencies via `dnf` package manager
2. Building Zentyal components from source
3. Configuring necessary services (MySQL, Redis, Nginx, etc.)
4. Setting up firewall rules and system configuration

## Prerequisites

- Rocky Linux 8 or 9 (64-bit)
- Minimum 2GB RAM (4GB+ recommended)
- 20GB free disk space
- Root or sudo access
- Network connectivity
- Internet access to download packages and repositories

## Installation Steps

### 1. Download the Installation Script

```bash
cd /path/to/zentyal
# Or download directly:
wget https://raw.githubusercontent.com/zentyal/zentyal/master/extra/zenbuntu-core/rocky-linux-install
```

### 2. Run the Installation Script

```bash
sudo bash rocky-linux-install
```

The script will:
- Verify Rocky Linux version compatibility
- Enable PowerTools/CRB and EPEL repositories
- Install base system packages
- Install MySQL/MariaDB and Redis
- Install Nginx and uWSGI
- Install Perl modules and dependencies
- Install additional services (DNS, Mail, VPN, Firewall, etc.)
- Create Zentyal user and directories
- Generate SSL certificates
- Configure the system

### 3. Access Zentyal Web Interface

After installation completes:

1. Open your browser and navigate to: `https://localhost` or `https://<server-ip>`
2. Accept the self-signed SSL certificate warning
3. Complete the initial Zentyal setup wizard
4. Configure modules (DNS, Mail, Firewall, etc.) as needed

## Installed Services

The installation script installs and configures:

| Service | Purpose |
|---------|---------|
| MariaDB | Database backend |
| Redis | Cache and session storage |
| Nginx | Reverse proxy and web server |
| uWSGI | Application server |
| Bind | DNS server |
| Postfix | SMTP mail server |
| Dovecot | IMAP/POP3 mail services |
| Chrony | NTP time synchronization |
| Firewalld | Firewall management |
| Suricata | Intrusion Detection/Prevention |
| ClamAV | Antivirus engine |
| OpenVPN | VPN services |
| Strongswan | IPSec VPN |
| Duplicity | Backup system |

## Configuration Files

After installation, key configuration files are located at:

```
/etc/zentyal/              - Zentyal configuration
/var/lib/zentyal/          - Zentyal data
/var/log/zentyal/          - Zentyal logs
/etc/nginx/conf.d/zentyal.conf - Nginx configuration
/etc/zentyal/ssl/          - SSL certificates
```

## Firewall Rules

The script automatically configures firewall rules for these ports:

- **80/tcp** - HTTP (redirects to HTTPS)
- **443/tcp** - HTTPS (Zentyal web UI)
- **22/tcp** - SSH (remote access)
- **3306/tcp** - MySQL/MariaDB
- **6379/tcp** - Redis
- **53/tcp, 53/udp** - DNS
- **25/tcp, 587/tcp** - SMTP (mail)
- **143/tcp, 993/tcp** - IMAP (mail)
- **110/tcp, 995/tcp** - POP3 (mail)
- **389/tcp, 636/tcp** - LDAP (directory)
- **1194/udp** - OpenVPN

## SELinux Configuration

The installation script sets SELinux to **permissive mode** to allow Zentyal to function properly. For production environments, you may want to configure SELinux policies appropriately:

```bash
# Check current SELinux status
getenforce

# Set to permissive (temporary until reboot)
sudo setenforce 0

# Make permanent (edit /etc/selinux/config)
sudo sed -i 's/^SELINUX=.*/SELINUX=permissive/' /etc/selinux/config
```

## Troubleshooting

### Services Not Starting

If MariaDB or other services fail to start:

```bash
# Check service status
sudo systemctl status mariadb
sudo systemctl status redis
sudo systemctl status nginx

# View logs
sudo journalctl -xe
sudo tail -f /var/log/zentyal/*
```

### SSL Certificate Issues

If Nginx fails to start due to SSL certificate issues:

```bash
# Regenerate SSL certificate
sudo openssl req -x509 -newkey rsa:2048 -keyout /etc/zentyal/ssl/zentyal.key \
    -out /etc/zentyal/ssl/zentyal.crt -days 365 -nodes \
    -subj "/C=US/ST=State/L=City/O=Organization/CN=zentyal.local"

# Restart Nginx
sudo systemctl restart nginx
```

### Database Connection Issues

If Zentyal can't connect to MariaDB:

```bash
# Check if MariaDB is running
sudo systemctl status mariadb

# Initialize if needed
sudo mysql_install_db --user=mysql

# Start service
sudo systemctl start mariadb
```

### Missing Perl Modules

If Perl modules are missing, install them manually:

```bash
# Using CPAN
sudo perl -MCPAN -e 'install "Module::Name"'

# Or using dnf if available
sudo dnf install perl-Module-Name
```

## Building Zentyal Modules

After the basic installation, you can build and install Zentyal modules:

```bash
# Navigate to Zentyal source
cd /opt/zentyal/main

# Build a specific module (e.g., firewall)
cd firewall
./configure
make
sudo make install

# Or build all modules
cd /opt/zentyal/main
for module in */; do
  cd "$module"
  if [ -f configure ]; then
    ./configure && make && sudo make install
  fi
  cd ..
done
```

## Upgrading Zentyal

To upgrade to the latest version:

```bash
# Update source code
cd /opt/zentyal
git pull

# Rebuild modules
cd /opt/zentyal/main
make clean
./configure
make
sudo make install
```

## Uninstalling

To uninstall Zentyal:

```bash
# Stop services
sudo systemctl stop nginx uwsgi redis mariadb

# Remove directories
sudo rm -rf /opt/zentyal
sudo rm -rf /etc/zentyal
sudo rm -rf /var/lib/zentyal
sudo rm -rf /var/log/zentyal

# Remove user
sudo userdel -r zentyal
```

## Support & Documentation

- **Official Wiki**: https://wiki.zentyal.org/
- **Development Guide**: https://wiki.zentyal.org/wiki/Zentyal_Development_and_Advanced_uses
- **GitHub Repository**: https://github.com/zentyal/zentyal
- **Issue Tracker**: http://tracker.zentyal.org

## Important Notes

1. **SELinux**: This installation disables SELinux enforcement for simplicity. For production use, configure SELinux policies appropriately.

2. **Firewall**: The installation opens necessary ports via firewalld. Adjust as needed for your security requirements.

3. **SSL Certificates**: Self-signed certificates are generated. For production, replace with certificates from a trusted CA.

4. **Database Passwords**: Set strong passwords for MySQL/MariaDB during initial setup.

5. **Backups**: Configure the Backup module to protect your data regularly.

6. **Updates**: Rocky Linux uses `dnf` for updates. Keep your system updated:
   ```bash
   sudo dnf update -y
   ```

## Differences from Ubuntu/Debian

When using Zentyal on Rocky Linux, note these differences:

| Aspect | Ubuntu/Debian | Rocky Linux |
|--------|---------------|------------|
| Package Manager | apt-get, apt | dnf, yum |
| Init System | systemd | systemd |
| Firewall | ufw (optional) | firewalld (default) |
| SSL Path | /etc/ssl | /etc/zentyal/ssl |
| SELinux | Optional | Enabled by default |
| Perl Packages | Debian naming | RHEL naming |

## Contributing

If you find issues with the Rocky Linux installation:

1. Check the [GitHub Issues](https://github.com/zentyal/zentyal/issues)
2. Submit a detailed bug report with:
   - Rocky Linux version
   - Installation script output
   - Error logs from `/var/log/zentyal/`
   - Steps to reproduce

---

**Last Updated**: 2024
**Tested On**: Rocky Linux 8.9, 9.x
**Zentyal Version**: 8.1+
