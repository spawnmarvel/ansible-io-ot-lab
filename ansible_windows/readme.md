# Ansible stack in Azure Proof of Concept (PoC) 


## Table of content

- [Ansible stack in Azure Proof of Concept (PoC)](#ansible-stack-in-azure-proof-of-concept-poc)
  - [Table of content](#table-of-content)
  - [DO417LS: Microsoft Windows Automation with Red Hat Ansible](#do417ls-microsoft-windows-automation-with-red-hat-ansible)
  - [Windows Guides](#windows-guides)
  - [15 Ansible Playbooks Example for Windows Administration](#15-ansible-playbooks-example-for-windows-administration)
  - [Ansible handles Windows updates natively example](#ansible-handles-windows-updates-natively-example)
- [Using Ansible and Windows](#using-ansible-and-windows)
  - [Managing Windows hosts with Ansible](#managing-windows-hosts-with-ansible)
    - [What is WinRM?](#what-is-winrm)
    - [WinRM Setup 5985/86 or 22 OpenSSH](#winrm-setup-598586-or-22-openssh)
  - [Install ansible-core and basic collections](#install-ansible-core-and-basic-collections)
- [Set up connections to windows](#set-up-connections-to-windows)
  - [Deploy windows vm with bicep](#deploy-windows-vm-with-bicep)
  - [Teardown windows vm with bicep](#teardown-windows-vm-with-bicep)
- [Windows playbooks](#windows-playbooks)
  - [ping\_windows.yml](#ping_windowsyml)
  - [configure\_log\_tracking\_windows.yml](#configure_log_tracking_windowsyml)



## DO417LS: Microsoft Windows Automation with Red Hat Ansible

Learn how to automate administration on Windows Server to enable your DevOps workflow. Microsoft Windows Automation with Red Hat Ansible is designed for Windows Server professionals without previous Ansible experience. 

https://www.glasspaper.no/en/courses/do417-microsoft-windows-automation-with-red-hat-ansible/

## Windows Guides

The following sections provide information on managing Windows hosts with Ansible.

Because Windows is a non-POSIX-compliant operating system, there are differences between how Ansible interacts with them and the way Windows works. These guides will highlight some of the differences between Linux/Unix hosts and hosts running Windows.

https://docs.ansible.com/projects/ansible/2.9/user_guide/windows.html

## 15 Ansible Playbooks Example for Windows Administration

https://gist.github.com/devops-school/52c8de8924555f91c50e3a016556060f

## Ansible handles Windows updates natively example


Yes, absolutely. Ansible handles Windows updates natively and can target specific Microsoft KB numbers across your Windows VMs (such as your OT target nodes) using the ansible.windows.win_updates module.

The module provides built-in parameters like include_kb to enforce precise patch selection, along with automatic reboot handling if an update requires it.


```yml
---
# Version: 1.0.0
# Description: Installs specific Microsoft KB updates on Windows target nodes and handles reboots automatically.

- name: Apply Targeted Windows Updates
  hosts: ot_windows_nodes
  gather_facts: false
  tasks:
    - name: Install specific Microsoft KB updates
      ansible.windows.win_updates:
        category_names:
          - SecurityUpdates
          - CriticalUpdates
          - UpdateRollups
        include_kb:
          - KB5034441
          - KB5034127
        state: installed
        reboot: true
        reboot_timeout: 1200
      register: kb_install_result

    - name: Display update execution summary
      ansible.ansible.builtin.debug:
        msg: >
          Host {{ inventory_hostname }} update status:
          Reboot required: {{ kb_install_result.reboot_required }}
          Updated count: {{ kb_install_result.installed_update_count }}
```

# Using Ansible and Windows

When using Ansible to manage Windows, many of the syntax and rules that apply for Unix/Linux hosts also apply to Windows, but there are still some differences when it comes to components like path separators and OS-specific tasks. This document covers details specific to using Ansible for Windows

* https://docs.ansible.com/projects/ansible/latest/os_guide/windows_usage.html


## Managing Windows hosts with Ansible

Managing Windows hosts is different from managing POSIX hosts. If you have managed nodes running Windows, review these topics.


### What is WinRM?

WinRM is a management protocol used by Windows to remotely communicate with another server. It is a SOAP-based protocol that communicates over HTTP/HTTPS and is included in all recent Windows operating systems. Since Windows Server 2012, WinRM has been enabled by default, but in some cases, extra configuration is required to use WinRM with Ansible.

Ansible can use WinRM through the psrp or winrm connection plugins. These plugins have their own Python requirements that are not included in the Ansible package and must be installed separately.

### WinRM Setup 5985/86 or 22 OpenSSH



* Windows	WinRM (HTTPS)	5986 (TCP)	Encrypted (Recommended)
* Windows	WinRM (HTTP)	5985 (TCP)	Unencrypted (unless using Kerberos/NTLM payload encryption)

SSH on Windows. Modern Windows Server and Windows 10/11 versions support OpenSSH. If you install and enable OpenSSH on Windows, Ansible can connect to it over TCP port 22 by setting ansible_connection=ssh and ansible_shell_type=powershell (or cmd)

Before Ansible can connect using WinRM, the Windows host must have a WinRM listener configured. This listener will listen on the configured port and accept incoming WinRM requests.

While this guide covers more details on how to enumerate, add, and remove listeners, you can run the following PowerShell snippet to setup the HTTP listener with the defaults:

```ps1
# Enables the WinRM service and sets up the HTTP listener
Enable-PSRemoting -Force

# Opens port 5985 for all profiles
$firewallParams = @{
    Action      = 'Allow'
    Description = 'Inbound rule for Windows Remote Management via WS-Management. [TCP 5985]'
    Direction   = 'Inbound'
    DisplayName = 'Windows Remote Management (HTTP-In)'
    LocalPort   = 5985
    Profile     = 'Any'
    Protocol    = 'TCP'
}
New-NetFirewallRule @firewallParams

# Allows local user accounts to be used with WinRM
# This can be ignored if using domain accounts
$tokenFilterParams = @{
    Path         = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System'
    Name         = 'LocalAccountTokenFilterPolicy'
    Value        = 1
    PropertyType = 'DWORD'
    Force        = $true
}
New-ItemProperty @tokenFilterParams
```

You can add a HTTPS listener with a self signed certificate, read more at the link


* https://docs.ansible.com/projects/ansible/latest/os_guide/intro_windows.html

## Install ansible-core and basic collections

We ran:

```bash
azureuser@ansiblectr01

sudo apt update
sudo apt install software-properties-common
sudo add-apt-repository --yes --update ppa:ansible/ansible
sudo apt install ansible

# install
sudo apt install ansible

# check v
ansible --version


# list collections
ansible-galaxy collection list


```

Yes—when you install the ansible meta-package from ppa:ansible/ansible via apt, you get ansible-core (which includes ansible.builtin) plus a curated bundle of popular collections (such as ansible.posix, community.general, and others) shipped by the ansible package.

There are many

```console

Collection                               Version
---------------------------------------- -------
amazon.aws                               11.4.0
ansible.mariadb                          6.0.2
ansible.mysql                            5.2.0
ansible.netcommon                        8.7.1
ansible.posix                            2.2.2
ansible.utils                            6.1.1
ansible.windows                          3.8.0
```

So we deault have ansible.windows.


# Set up connections to windows

## Deploy windows vm with bicep


Verify OT subnet ID and existing IPs:

```bash

az network vnet subnet list --resource-group "NetworkWatcherRG" --vnet-name "vnet_swc_01" --query "[].{name:name,prefix:addressPrefix,id:id}" --output table

Name
------
iDMZ
OT

az network nic list --resource-group "NetworkWatcherRG" --query "[].{nic:name,ip:ipConfigurations[0].privateIPAddress}" --output table


```

Compile Bicep and make scripts executable:


```bash

azureuser@ansiblectr01:

cd ansible-io-ot-lab/ansible_windows/azure_iac_bicep/scripts

chmod +x scripts/win_check_what_if.sh scripts/win_deploy.sh
az bicep build --file bicep/win_vm.bicep

```

Run what-if preview:


```bash

export WIN_ADMIN_PASSWORD='YourStrongWindowsPassword123!'

# Check it
bash win_check_what_if.sh

# Deploy
bash win_deploy.sh
```

Result

```console
Creating Resource Group: Rg-swc-aveva-01
Deploying win01.bicepparam into Rg-swc-aveva-01...
Name    State      Timestamp                         Mode         ResourceGroup
------  ---------  --------------------------------  -----------  ---------------
win_vm  Succeeded  2026-12-11T21:11:44.557609+00:00  Incremental  Rg-swc-aveva-01
All Windows VM deployments completed.
```


## Teardown windows vm with bicep

```bash

```


# Windows playbooks


## ping_windows.yml


## configure_log_tracking_windows.yml

