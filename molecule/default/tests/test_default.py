import os
import testinfra.utils.ansible_runner

testinfra_hosts = testinfra.utils.ansible_runner.AnsibleRunner(
    os.environ['MOLECULE_INVENTORY_FILE']).get_hosts('all')


def test_hostname_file(host):
    hostname_file = host.file("/etc/hostname")
    assert hostname_file.contains("instance")


def test_host_file(host):
    localhost = host.addr("instance")
    assert '127.0.0.1' in localhost.ip_addresses


def test_users(host):
    assert host.user("test_sudo_user").exists
    assert 'sudo' in host.user("test_sudo_user").groups
    assert host.user("test_standard_user").exists
    assert 'sudo' not in host.user("test_standard_user").groups
    assert 'bar' in host.user("test_standard_user").groups


def test_locale(host):
    assert 'LANG=en_US.UTF-8' in host.run("localectl status").stdout


def test_locale_list(host):
    locale_list = host.run("localectl list-locales").stdout
    assert 'fr_FR' in locale_list
    assert 'ar_IN' in locale_list
    assert 'ga_IE' in locale_list
    assert 'fr_LU' in locale_list


def test_ntp(host):
    assert ('System clock synchronized: yes' in host.run("timedatectl status").stdout
            or 'NTP enabled: yes' in host.run("timedatectl status").stdout)


def test_sudo_nopasswd(host):
    assert 'uid=0' in host.run("sudo -i -u test_sudo_user sudo -i id").stdout


def test_common_packages_installed(host):
    """Test that common packages are installed."""
    packages = [
        "vim",
        "htop",
        "unzip",
        "zip",
        "tree",
        "traceroute",
    ]
    for package in packages:
        assert host.package(package).is_installed


def get_distro_info(host):
    """Get distribution information."""
    os_family = host.system_info.type
    os_release = host.system_info.release

    # Convert version string to major version
    if '.' in os_release:
        major_version = os_release.split('.')[0]
    else:
        major_version = os_release

    return os_family, major_version


def test_distribution_specific_packages(host):
    """Test that distribution-specific packages are installed correctly."""
    os_family, major_version = get_distro_info(host)

    if os_family.lower() == 'debian':
        # Test for Debian/Ubuntu specific packages
        if int(major_version) >= 24:  # Ubuntu 24.04+
            assert host.package("netcat-traditional").is_installed
        else:  # Ubuntu 22.04 and earlier
            # Some versions use netcat-openbsd instead of just netcat
            assert (host.package("netcat").is_installed or
                    host.package("netcat-openbsd").is_installed)

    elif os_family.lower() == 'redhat':
        # Test for RedHat/CentOS specific packages
        if int(major_version) >= 8:  # CentOS/RHEL 8+
            assert host.package("nmap-ncat").is_installed
        else:  # CentOS/RHEL 7
            assert host.package("nmap-ncat").is_installed or host.package("netcat").is_installed


def test_epel_repository(host):
    """Test that EPEL repository is configured for RedHat/CentOS."""
    os_family, _ = get_distro_info(host)

    if os_family.lower() == 'redhat':
        # Check if epel-release is installed
        assert host.package("epel-release").is_installed

        # Verify that the EPEL repo is enabled
        if host.exists("dnf"):
            cmd = host.run("dnf repolist | grep -i epel")
        else:
            cmd = host.run("yum repolist | grep -i epel")

        assert cmd.rc == 0


def test_ssh_config(host):
    """Test SSH configuration."""
    sshd_config = host.file("/etc/ssh/sshd_config")

    # Check security settings
    assert sshd_config.contains("PasswordAuthentication no")
    assert sshd_config.contains("PermitRootLogin no")


def test_motd_exists(host):
    """Test that MOTD files are properly configured."""
    motd_files = [
        "/etc/update-motd.d/00-figlet",
        "/etc/update-motd.d/10-banner",
        "/etc/update-motd.d/20-system-info",
        "/etc/update-motd.d/30-need-reboot",
        "/etc/update-motd.d/colors"
    ]

    for file in motd_files:
        assert host.file(file).exists
        assert host.file(file).mode == 0o755
