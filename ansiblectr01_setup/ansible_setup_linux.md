# Ansible setup Linux

## Table of content

- [Ansible setup Linux](#ansible-setup-linux)
  - [Table of content](#table-of-content)
  - [Whitelisted repo for ansiblectr01](#whitelisted-repo-for-ansiblectr01)
  - [1. Install ansible on ubuntu 26.04 via ppa](#1-install-ansible-on-ubuntu-2604-via-ppa)
  - [1.1 Alternative Ansible via Ubuntu archive](#11-alternative-ansible-via-ubuntu-archive)
  - [2. Create folder structure example](#2-create-folder-structure-example)
  - [3. Setup ssh](#3-setup-ssh)
  - [4. Populate folder structure](#4-populate-folder-structure)
  - [5. Run ping pong](#5-run-ping-pong)
  - [6. Set up apt-cacher-ng (allow-list must be implemented by firewall team)](#6-set-up-apt-cacher-ng-allow-list-must-be-implemented-by-firewall-team)
    - [6.1 Allowed remote repositories](#61-allowed-remote-repositories)
      - [Scenario](#scenario)
    - [6.2 Verify playbook updates on hosts](#62-verify-playbook-updates-on-hosts)
    - [6.3 Veriy manual update on zabbix01](#63-veriy-manual-update-on-zabbix01)


## Whitelisted repo for ansiblectr01

| Rule ID    | Source Host    | Source Zone     | Destination FQDN / Host                          | Destination Zone    | Protocol / Port | Purpose                                                            |
| :--------- | :------------- | :-------------- | :----------------------------------------------- | :------------------ | :-------------- | :----------------------------------------------------------------- |
| **FW-01a** | `ansiblectr01` | Zone 2.5 (iDMZ) | `archive.ubuntu.com`, `security.ubuntu.com`      | External / Internet | TCP 80, 443     | Ubuntu base OS packages, security patches, and system dependencies |
| **FW-01b. NOTE** | `ansiblectr01` | Zone 2.5 (iDMZ) | `ppa.launchpadcontent.net`, `galaxy.ansible.com` | External / Internet | TCP 80, 443     | Ansible PPA repository and Ansible Galaxy collection access        |
| **FW-01c** | `ansiblectr01` | Zone 2.5 (iDMZ) | `repo.zabbix.com`                                | External / Internet | TCP 80, 443     | Zabbix official repository and package updates                     |


FW-01b:

* The https://ppa.launchpadcontent.net/ansible/ansible/ubuntu/,  ppa.launchpadcontent.net should be enough.
* [https://ppa.launchpadcontent.net/ansible/ansible/ubuntu/](https://ppa.launchpadcontent.net/ansible/ansible/ubuntu/) provides the community ansible package, which bundles ansible-core (including ansible.builtin) together with a large curated set of community collections (such as community.general, ansible.posix, community.docker, community.mysql, ansible.netcommon, etc.).

> [!NOTE]  
> Highlights information that users should take into account, even when skimming.
> If you do not need the latest Ansible version.
> Removed ppa.launchpadcontent.net: FW-01b is gone, and ansible / ansible-core installation uses the Ubuntu archive (FW-01a) instead.


FW-01a:

* May differ depending on what is used: Azure, Google, AWS, proxmox, vmvare etc.


## 1. Install ansible on ubuntu 26.04 via ppa

```bash

cat /etc/os-release
PRETTY_NAME="Ubuntu 26.04.1 LTS"


# Check with curl
curl -IL https://ppa.launchpadcontent.net
# HTTP/1.1 200 

sudo apt update
sudo apt install software-properties-common
sudo add-apt-repository --yes --update ppa:ansible/ansible
sudo apt install ansible

# install
# Full collection bundle: Unlike ansible-core alone, the ansible meta-package pulls in ansible-core plus a large set of community and vendor collections and Python dependencies.
sudo apt install ansible

# Check core version and paths:
ansible --version

# check collections
ansible-galaxy collection list

# Check community package version
ansible-community --version

apt-cache policy ansible ansible-core
ansible:
  Installed: 14.5.0-1ppa~resolute
  Candidate: 14.5.0-1ppa~resolute
  Version table:
 *** 14.5.0-1ppa~resolute 500
        500 https://ppa.launchpadcontent.net/ansible/ansible/ubuntu resolute/main amd64v3 Packages
        100 /var/lib/dpkg/status
     13.1.0+dfsg-1ubuntu1 500
        500 http://azure.archive.ubuntu.com/ubuntu resolute/universe amd64v3 Packages
ansible-core:
  Installed: 2.21.5-1ppa~resolute
  Candidate: 2.21.5-1ppa~resolute
  Version table:
 *** 2.21.5-1ppa~resolute 500
        500 https://ppa.launchpadcontent.net/ansible/ansible/ubuntu resolute/main amd64v3 Packages
        100 /var/lib/dpkg/status
     2.20.1-1ubuntu0.1 500
        500 http://azure.archive.ubuntu.com/ubuntu resolute-updates/universe amd64v3 Packages
     2.20.1-1 500
        500 http://azure.archive.ubuntu.com/ubuntu resolute/universe amd64v3 Package
```

Installing Ansible on Ubuntu

Ubuntu provides Ansible packages through a Personal Package Archive (PPA) that contains more recent versions than the standard repositories.

Ubuntu builds are available in a PPA here.

https://launchpad.net/~ansible/+archive/ubuntu/ansible


* https://docs.ansible.com/projects/ansible/latest/installation_guide/installation_distros.html


Newer releases: The official Ansible PPA tracks newer upstream ansible and ansible-core versions sooner than a static Ubuntu release snapshot.

Here you must allow outbound TCP 443 (HTTPS) and TCP 80 (HTTP) to ppa.launchpadcontent.net to get the latest or more recent version.

## 1.1 Alternative Ansible via Ubuntu archive


> [!NOTE]  
> This is equally as good as ppa, just a version lower or two.

```bash

cat /etc/os-release
PRETTY_NAME="Ubuntu 26.04.1 LTS"

sudo apt update

# Run apt-cache policy after updating your package index to inspect the exact version and repository source (Candidate) before installing anything
apt-cache policy ansible ansible-core

ansible:
  Installed: (none)
  Candidate: 13.1.0+dfsg-1ubuntu1
  Version table:
     13.1.0+dfsg-1ubuntu1 500
        500 http://azure.archive.ubuntu.com/ubuntu resolute/universe amd64v3 Packages
ansible-core:
  Installed: (none)
  Candidate: 2.20.1-1ubuntu0.1
  Version table:
     2.20.1-1ubuntu0.1 500
        500 http://azure.archive.ubuntu.com/ubuntu resolute-updates/universe amd64v3 Packages
     2.20.1-1 500
        500 http://azure.archive.ubuntu.com/ubuntu resolute/universe amd64v3 Packages


# Full collection bundle: Unlike ansible-core alone, the ansible meta-package pulls in ansible-core plus a large set of community and vendor collections and Python dependencies.
sudo apt install ansible



```

Archive stability & caching: Ubuntu's resolute archive already provides ansible 13.1.0 and ansible-core 2.20.1 (supported until May 31, 2027) and works directly with your existing archive.ubuntu.com / APT Cacher NG setup without extra external repository rules.


## 2. Create folder structure example


```bash
mkdir ansble-io_ot_lab
cd io_ot_lab
mkdir inventory
cd inventory
touch hosts_azure.ini
cd..
mkdir playbooks
touch ansible.cfg

ls
ansible.cfg  inventory  playbooks


# permission annd access to /opt/ansible, our log dir used in ansible.cfg
sudo mkdir -p /opt/ansible
sudo chown -R azureuser:azureuser /opt/ansible
```

Now you can start with populating ansible.cfg with some basic information.

* https://docs.ansible.com/projects/ansible/latest/reference_appendices/config.html

```bash
#  Verification: Run ansible-config view to confirm the active configuration.
ansible-config

# or view your active ansible.cfg configuration file cleanly, use the view action argument:
ansible-config view
```

## 3. Setup ssh

Usually the vm team only sets up 1 admin account on vms, we dont want to use that account.

Ask them always to set up 2 accounts:

1. Admin sudo
2. ansibleman sudo


First we must make a key.

ssh-keygen is a command-line utility used to generate, manage, and convert cryptographic authentication keys for the Secure Shell (SSH) protocol.


```bash
azureuser@ansiblectr01

ssh-keygen -t rsa -b 4096 -N "" -f ~/.ssh/id_rsa

ls -la ~/.ssh/id_rsa.pub

# We copy Public Key to Target Node in a later step

# If we already have a dedicated user on remote host, we can do:

# Copy Public Key to Target Node
ssh-copy-id -i ~/.ssh/id_rsa.pub ansibleman@10.68.68.5

# ssh login with key no pass
ssh ansibleman@10.68.68.5

whoami

```

> [!NOTE]  
> Highlights information that users should take into account, even when skimming.
> The best thing is to create a new user for Ansible, if the vm team has not already doen so, view steps below:


1.Log in directly to the VM and write the script:Connect to the VM over SSH or console, create create_ansibleman.sh, and mark it executable.


```bash
azureuser@ansiblectr01

cd /home/azureuser/ansible-io-ot-lab/ansiblectr01_setup

# 10.68.68.5 zabbix01
# 10.68.68.6 mysql01
# 10.68.20.4 zabbix02

scp ~/ansible-io-ot-lab/ansiblectr01_setup/create_ansibleman.sh azureuser@10.68.68.5:~/create_ansibleman.sh

# copy the pub key also
scp ~/.ssh/id_rsa.pub azureuser@10.68.68.5:~/ansibleman_key.pub
```

create_ansibleman.sh is now copied to zabbix01 (10.68.68.5). Next, run it with sudo on zabbix01 (passing your SSH public key if you want key-based login set up in the same step) and verify ansibleman and passwordless sudo

2.Execute the script with sudo and pass your control-node public key:Run the script with sudo so ansibleman gets a home directory, passwordless sudo, and your SSH public key from ansiblectr01.

```bash

ssh azureuser@10.68.68.5
ls
# ansibleman_key.pub  create_ansibleman.sh

chmod +x ~/create_ansibleman.sh
sudo ANSIBLEMAN_SSH_PUBKEY_FILE="$HOME/ansibleman_key.pub" ~/create_ansibleman.sh


```

Log

```console
Created user ansibleman with locked password.
Configured passwordless sudo in /etc/sudoers.d/ansibleman.
Added SSH public key for ansibleman.
Done for ansibleman.
```

3.Verify passwordless sudo and key login:Test sudo -n as ansibleman on the VM, and test SSH login from your control node once Ansible/SSH is in place.


```bash
# azureuser@zabbix01:
sudo -i -u ansibleman sudo -n whoami
# root
rm -f ~/ansibleman_key.pub

# exit the vm and back to ansiblectr01
exit
```

## 4. Populate folder structure 

Now use your new ansibleman as user for the first server


```bash
azureuser@ansiblectr01

sudo nano inventory/hosts.ini

# verify list

ansible-inventory -i inventory/hosts.ini --list
```

hosts_azure.ini

```ini
# Version: 2.0.0
# Description: Multi-zone Ansible static inventory defining topological zones, functional roles, and connection parameters.

[control_node]
ansiblectr01 ansible_host=10.68.68.4 ansible_user=azureuser ansible_connection=local

[zabbix_servers]
zabbix01 ansible_host=10.68.68.5 ansible_user=ansibleman ansible_ssh_private_key_file=~/.ssh/id_rsa
```

## 5. Run ping pong


```bash

azureuser@ansiblectr01

# Single host example:
ansible -i inventory/hosts_azure.ini all -m ping --limit zabbix01

# Or group example:
ansible -i inventory/hosts_azure.ini all -m ping --limit zabbix_servers

```

Log

```console
zabbix01 | SUCCESS => {
    "ansible_facts": {
        "discovered_interpreter_python": "/usr/bin/python3.14"
    },
    "changed": false,
    "ping": "pong"
}
```


## 6. Set up apt-cacher-ng (allow-list must be implemented by firewall team)

> [!NOTE]  
> Highlights information that users should take into account, even when skimming.
> You do not need this for Ansible, this is for proxy in order to give air gapped limnux vms the possibilities to be updated offline.
> If you just want to play with Ansible, you can do that now.



View Firewall and practical information in readme.md

```bash

azureuser@ansiblectr01

# This is part of archive.ubuntu.com

sudo apt update
sudo apt install apt-cacher-ng 

# Allow HTTP tunnels through Apt-Cacher NG? Yes

# Apache 2 is just for serving the zabbix windows msi to windows nodes at a later stage
sudo apt install apache2


```

### 6.1 Allowed remote repositories

```bash

azureuser@ansiblectr01

# Backup the existing configuration file
sudo cp /etc/apt-cacher-ng/acng.conf /etc/apt-cacher-ng/acng.conf.bak

# check what we have first
sudo grep -E "PassThroughPattern|Remap-(ubuntu|ppa|ansible|zabbix)" /etc/apt-cacher-ng/acng.conf

# The grep results show that PassThroughPattern is currently commented out or set to specific defaults, and none of your custom Remap rules are present yet.

# You can safely add your whitelisted repositories and update the PassThroughPattern to allow secure connections.

# Run the following command block to append your repository remapping rules to /etc/apt-cacher-ng/acng.conf:
sudo bash -c 'cat << '\''EOF'\'' >> /etc/apt-cacher-ng/acng.conf

# Ubuntu official mirrors and security updates
Remap-ubuntu: ubuntu.com archive.ubuntu.com security.ubuntu.com ; security.ubuntu.com/ubuntu

# Zabbix official repository
Remap-zabbix: repo.zabbix.com ; repo.zabbix.com/
EOF'

sudo tail -n 15 /etc/apt-cacher-ng/acng.conf

# Append the PassThroughPattern rule to allow secure APT traffic handling:
sudo bash -c 'echo "PassThroughPattern: .*" >> /etc/apt-cacher-ng/acng.conf'

sudo systemctl restart apt-cacher-ng

sudo systemctl status apt-cacher-ng

```

/etc/apt/apt.conf.d/01proxy only configures APT (apt, apt-get, apt-cache). Tools outside APT—such as wget, curl, Python, and ansible.builtin.get_url—do not read /etc/apt/apt.conf.d/.

/etc/apt/apt.conf.d/01proxy only configures APT (apt, apt-get, apt-cache). Tools outside APT—such as wget, curl, Python, and ansible.builtin.get_url—do not read /etc/apt/apt.conf.d/.

What your acng.conf changes on ansiblectr01 do for you:

* Remap-zabbix: repo.zabbix.com ; [repo.zabbix.com/](https://repo.zabbix.com/) lets APT cache and serve packages from repo.zabbix.com through apt-cacher-ng once the Zabbix repository is added to APT sources.

* PassThroughPattern: .* allows HTTPS/CONNECT traffic to pass through apt-cacher-ng for APT repositories that use HTTPS.

#### Scenario

Download the .deb on ansiblectr01 (or delegate_to: ansiblectr01) and copy it to /tmp/ on zabbix01 with ansible.builtin.copy

Once zabbix-release_latest_7.0+ubuntu26.04_all.deb is staged onto /tmp/ on zabbix01 and installed with ansible.builtin.apt (deb: ...), APT will read the new Zabbix repository configuration and route future apt update and apt upgrade / package installs for Zabbix through your /etc/apt/apt.conf.d/01proxy setting and apt-cacher-ng on ansiblectr01 (10.68.68.4:3142).


### 6.2 Verify playbook updates on hosts


```bash

azureuser@ansiblectr01

# run

ansible-playbook -i inventory/hosts_azure.ini playbooks/linux/configure_apt_cacher_ng.yml


# run an update

ansible-playbook -i inventory/hosts_azure.ini playbooks/linux/update_linux_vms.yml
```

### 6.3 Veriy manual update on zabbix01


```bash
ssh ansibleman@10.68.68.5

sudo apt update

sudo apt upgrade

```

![zabbix01 update](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/images/zabbix01_update.png)

Stop the apt cacher ng and verify no updates possible on zabbix01

```bash
azureuser@ansiblectr01

sudo systemctl stop apt-cacher-ng

ssh ansible@10.68.68.5

sudo apt update
```

No updates

The Connection refused error on port 3142 confirms that zabbix01 is actively trying to route its package updates through your controller's proxy, but the proxy service is currently stopped or unreachable.

Yes, exactly. The connection refusal error when the proxy service was stopped—followed by the successful package fetch once started—proves that zabbix01 relies entirely on your internal proxy (ansiblectr01 at 10.68.68.4:3142) for package updates.

![zabbix01 update fail](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/images/zabbix01_update_fail.png)