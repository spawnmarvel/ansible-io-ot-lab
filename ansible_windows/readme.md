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
- [Deploy and teardown windows vm](#deploy-and-teardown-windows-vm)
  - [Deploy windows vm and public ip with bicep](#deploy-windows-vm-and-public-ip-with-bicep)
  - [Teardown windows vm with bicep](#teardown-windows-vm-with-bicep)
  - [Set up winrm](#set-up-winrm)
    - [1. 01\_create\_ansible\_user\_win.ps1](#1-01_create_ansible_user_winps1)
    - [2. 02\_create\_winrm\_self\_signed\_cert.ps1](#2-02_create_winrm_self_signed_certps1)
    - [4. Verify](#4-verify)
- [Set up ansible](#set-up-ansible)
- [ad hoc commands](#ad-hoc-commands)
  - [Check port 5986](#check-port-5986)
  - [Ping with -vvv](#ping-with--vvv)
- [Windows playbooks](#windows-playbooks)
  - [playbooks/windows/ping\_hosts.yml](#playbookswindowsping_hostsyml)
  - [playbooks/windows/audit\_kb\_cve\_2026\_142748.yml](#playbookswindowsaudit_kb_cve_2026_142748yml)
  - [How to handle --ask-pass and use a safe solution](#how-to-handle---ask-pass-and-use-a-safe-solution)
    - [host\_vars](#host_vars)
  - [playbooks/windows/ping\_hosts.yml](#playbookswindowsping_hostsyml-1)
  - [playbooks/windows/audit\_kb\_cve\_2026\_142748.yml](#playbookswindowsaudit_kb_cve_2026_142748yml-1)
  - [playbooks/windows/deploy\_zabbix\_agent2\_to\_windows.yml](#playbookswindowsdeploy_zabbix_agent2_to_windowsyml)
  - [deploy kb manual TODO](#deploy-kb-manual-todo)
  - [playbooks/windows/deploy\_kb.yml TODO](#playbookswindowsdeploy_kbyml-todo)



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

## Using Ansible and Windows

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


# Deploy and teardown windows vm

## Deploy windows vm and public ip with bicep


Verify OT subnet ID and existing IPs:

```bash

az network vnet subnet list --resource-group "NetworkWatcherRG" --vnet-name "vnet_swc_01" --query "[].{name:name,prefix:addressPrefix,id:id}" --output table

Name
------
iDMZ
OT

```

Run what-if preview:


```bash

azureuser@ansiblectr01:

cd ansible-io-ot-lab/ansible_windows/azure_iac_bicep/scripts

export WIN_ADMIN_PASSWORD='YourStrongWindowsPassword123!'

# Check it
bash win_check_what_if.sh

# It should be success
```

Deploy it

```bash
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

## Set up winrm

### 1. 01_create_ansible_user_win.ps1
  
```ps1
# Version: 1.1.0
# Description: Creates or updates local administrator user ansible_user_win on win01 using ADSI.

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$ComputerName = $env:COMPUTERNAME
$AdminUser = 'ansible_user_win'

$SecurePassword = Read-Host -AsSecureString "Enter password for $AdminUser"
$Bstr = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($SecurePassword)
try {
    $PlainPassword = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto($Bstr)
}
finally {
    if ($Bstr -ne [IntPtr]::Zero) {
        [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($Bstr)
    }
}

$Computer = [ADSI]"WinNT://$ComputerName,computer"

$UserExists = $false
foreach ($Child in $Computer.Children) {
    if ($Child.SchemaClassName -eq 'User' -and $Child.Name -eq $AdminUser) {
        $UserExists = $true
        break
    }
}

if (-not $UserExists) {
    $User = $Computer.Create('User', $AdminUser)
    $User.SetPassword($PlainPassword)
    $User.Put('FullName', 'Ansible Automation User')
    $User.Put('Description', 'Local administrator account for Ansible WinRM management')
    $User.SetInfo()
    Write-Output "Created local user: $AdminUser"
}
else {
    $User = [ADSI]"WinNT://$ComputerName/$AdminUser,user"
    $User.SetPassword($PlainPassword)
    $User.SetInfo()
    Write-Output "Updated password for existing local user: $AdminUser"
}

$PlainPassword = $null

# Set password never expires (ADS_UF_DONT_EXPIRE_PASSWD = 0x10000 = 65536)
$User = [ADSI]"WinNT://$ComputerName/$AdminUser,user"
$Flags = [int]$User.UserFlags.Value
if (($Flags -band 65536) -eq 0) {
    $User.UserFlags = $Flags -bor 65536
    $User.SetInfo()
}

# Find local Administrators group (well-known RID 544 / alias name)
$AdminsGroup = $null
foreach ($Child in $Computer.Children) {
    if ($Child.SchemaClassName -eq 'Group' -and $Child.Name -eq 'Administrators') {
        $AdminsGroup = $Child
        break
    }
}
if ($null -eq $AdminsGroup) {
    $AdminsGroup = [ADSI]"WinNT://$ComputerName/Administrators,group"
}

$UserAdsPath = "WinNT://$ComputerName/$AdminUser"
$IsMember = $false
foreach ($Member in @($AdminsGroup.Invoke('Members'))) {
    $MemberPath = $Member.GetType().InvokeMember('AdsPath', 'GetProperty', $null, $Member, $null)
    if ($MemberPath -eq $UserAdsPath) {
        $IsMember = $true
        break
    }
}

if (-not $IsMember) {
    $AdminsGroup.Add($UserAdsPath)
    Write-Output "Added $AdminUser to Administrators group"
}
else {
    Write-Output "$AdminUser is already in Administrators group"
}
```

Result

```console
Created local user: ansible_user_win
Added ansible_user_win to Administrators group
```

![win user](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/images/win_user.png)

### 2. 02_create_winrm_self_signed_cert.ps1

```ps1
# Version: 1.0.0
# Description: Creates a self-signed certificate for WinRM on win01 (10.68.20.5).

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$HostName = $env:COMPUTERNAME
$IpAddress = '10.68.20.5'
$DnsNames = @($HostName, $IpAddress)
if ($HostName -ne 'win01') {
    $DnsNames += 'win01'
}

$Cert = New-SelfSignedCertificate `
    -DnsName $DnsNames `
    -CertStoreLocation "Cert:\LocalMachine\My" `
    -NotAfter (Get-Date).AddYears(3)

Write-Output "Created self-signed certificate"
Write-Output "Subject    : $($Cert.Subject)"
Write-Output "Thumbprint : $($Cert.Thumbprint)"
Write-Output "NotAfter   : $($Cert.NotAfter)"
```

Result

```console
Created self-signed certificate
Subject    : CN=aveva01
Thumbprint : B624AE0ABDFBD854764770ADCABF29D0C4C72056
NotAfter   : 12/11/2029 21:42:15
```

3. 03_configure_winrm_listener.ps1

```ps1
# Version: 1.0.0
# Description: Enables WinRM and configures HTTPS (5986) and HTTP (5985) listeners and firewall rules.

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$HostName = $env:COMPUTERNAME
$IpAddress = '10.68.20.5'

$Cert = Get-ChildItem -Path "Cert:\LocalMachine\My" |
    Where-Object { $_.Subject -like "*$HostName*" -or $_.Subject -like "*$IpAddress*" -or $_.Subject -like "*win01*" } |
    Sort-Object NotAfter -Descending |
    Select-Object -First 1

if ($null -eq $Cert) {
    throw "No matching certificate found in Cert:\LocalMachine\My. Run 02_create_winrm_self_signed_cert.ps1 first."
}

Enable-PSRemoting -Force -SkipNetworkProfileCheck | Out-Null
Set-Service -Name WinRM -StartupType Automatic
Start-Service -Name WinRM

Get-ChildItem -Path WSMan:\localhost\Listener | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue

New-Item -Path WSMan:\localhost\Listener `
    -Transport HTTPS `
    -Address * `
    -CertificateThumbprint $Cert.Thumbprint `
    -Force | Out-Null

New-Item -Path WSMan:\localhost\Listener `
    -Transport HTTP `
    -Address * `
    -Force | Out-Null

Set-Item -Path WSMan:\localhost\Service\Auth\Basic -Value $true
Set-Item -Path WSMan:\localhost\Service\Auth\CredSSP -Value $false

$HttpsRule = Get-NetFirewallRule -Name "WinRM-HTTPS-In-TCP" -ErrorAction SilentlyContinue
if ($null -eq $HttpsRule) {
    New-NetFirewallRule -Name "WinRM-HTTPS-In-TCP" `
        -DisplayName "Windows Remote Management (HTTPS-In)" `
        -Enabled True `
        -Direction Inbound `
        -Protocol TCP `
        -LocalPort 5986 `
        -Action Allow | Out-Null
}
else {
    Enable-NetFirewallRule -Name "WinRM-HTTPS-In-TCP" | Out-Null
}

$HttpRule = Get-NetFirewallRule -Name "WINRM-HTTP-In-TCP" -ErrorAction SilentlyContinue
if ($null -ne $HttpRule) {
    Enable-NetFirewallRule -Name "WINRM-HTTP-In-TCP" | Out-Null
}

Write-Output "WinRM listeners configured using thumbprint: $($Cert.Thumbprint)"
```

Result

```console
WinRM listeners configured using thumbprint: B624AE0ABDFBD854764770ADCABF29D0C4C72056
```


![win port](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/images/win_port.png)

### 4. Verify

```ps1
net user ansible_user_win
net localgroup Administrators
```

# Set up ansible

We need to set up some files and not mix it with ansible for linux


```bash

ansiblectr01

cd ansible-io-ot-lab

cd inventory/

touch host_windows.ini

sudo nano host_windows.ini

```

hosts_windows.ini

```ini
[windows]
aveva01 ansible_host=10.68.20.5

[windows:vars]
ansible_user=ansible_user_win
ansible_connection=winrm
ansible_port=5986
ansible_winrm_transport=basic
# Some issue here
# ansible_winrm_transport=ntlm
ansible_winrm_server_cert_validation=ignore
```


# ad hoc commands


## Check port 5986

```bash
ansiblectr01

nc -zv -w 3 10.68.20.5 5986
Connection to 10.68.20.5 5986 port [tcp/*] succeeded!

```

## Ping with -vvv

```bash

ansiblectr01

cd ~/ansible-io-ot-lab

# Troubleshoot if needed
ansible aveva01 -i inventory/hosts_windows.ini -m ansible.windows.win_ping -k -vvv

ansible aveva01 -i inventory/hosts_windows.ini -m ansible.windows.win_ping -k 
# password for ansible_user_win the useer we made
SSH password:
```

Result

```console
aveva01 | SUCCESS => {
    "changed": false,
    "ping": "pong"
}
```

# Windows playbooks


## playbooks/windows/ping_hosts.yml


```bash

ansible-io-ot-lab/ansible_windows

ansible-playbook -i inventory/hosts_windows.ini playbooks/windows/ping_hosts.yml --ask-pass
SSH password:
```

Result

```bash
PLAY [Verify Connectivity Across Purdue Lab Nodes] ******************************************

TASK [Ping all inventory hosts] *************************************************************
ok: [aveva01]

PLAY RECAP **********************************************************************************
aveva01                    : ok=1    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0

```


## playbooks/windows/audit_kb_cve_2026_142748.yml

```bash

--syntax-check 

--check

--diff

--limit

cd ~/ansible-io-ot-lab
ansible-playbook -i inventory/hosts_windows.ini playbooks/windows/audit_kb_cve_2026_142748.yml --syntax-check --ask-pass

ansible-playbook -i inventory/hosts_windows.ini playbooks/windows/audit_kb_cve_2026_142748.yml  --ask-pass
SSH password:
```

Result

```console
TASK [Display KB installation summary] *********************************************************************************
Saturday 12 December 2026  09:37:47 +0000 (0:00:00.057)       0:00:06.949 *****
ok: [aveva01] => (item=KB5134786) => {
    "msg": "KB5134786 -> Installed: False (Not found)"
}
ok: [aveva01] => (item=KB5137282) => {
    "msg": "KB5137282 -> Installed: True (Get-HotFix)"
}
ok: [aveva01] => (item=KB5137284) => {
    "msg": "KB5137284 -> Installed: False (Not found)"
}
ok: [aveva01] => (item=KB5137285) => {
    "msg": "KB5137285 -> Installed: False (Not found)"
}
ok: [aveva01] => (item=KB5137287) => {
    "msg": "KB5137287 -> Installed: False (Not found)"
}
ok: [aveva01] => (item=KB5137288) => {
    "msg": "KB5137288 -> Installed: False (Not found)"
}
ok: [aveva01] => (item=KB5137289) => {
    "msg": "KB5137289 -> Installed: False (Not found)"
}
ok: [aveva01] => (item=KB5137290) => {
    "msg": "KB5137290 -> Installed: False (Not found)"
}
ok: [aveva01] => (item=KB5137295) => {
    "msg": "KB5137295 -> Installed: False (Not found)"
}
ok: [aveva01] => (item=KB5137297) => {
    "msg": "KB5137297 -> Installed: False (Not found)"
}
ok: [aveva01] => (item=KB5137299) => {
    "msg": "KB5137299 -> Installed: False (Not found)"
}
ok: [aveva01] => (item=KB5138063) => {
    "msg": "KB5138063 -> Installed: False (Not found)"
}
ok: [aveva01] => (item=KB5139776) => {
    "msg": "KB5139776 -> Installed: False (Not found)"
}
ok: [aveva01] => (item=KB5139772) => {
    "msg": "KB5139772 -> Installed: False (Not found)"
}

PLAY RECAP *************************************************************************************************************
aveva01                    : ok=4    changed=1    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0

```

## How to handle --ask-pass and use a safe solution

Lets follow what did did for linux.

Matches the exact pattern from your Linux zabbix_server_7 role (vars/main.yml tracked in Git as a safe template/example, and vars/vault.yml created locally on the control node and excluded via .gitignore).

How This Pattern Works for Windows host_vars

* host_vars/<host>/main.yml (committed to Git): Safe template/example file showing the variable structure with dummy/placeholder values or documentation comments—never real passwords.

* host_vars/<host>/vault.yml (created locally on ansiblectr01 & git-ignored): Contains the real encrypted ansible_user and ansible_password for that host, encrypted with .vault/pass_wind.txt.

* Precedence note: Because Ansible loads files inside host_vars/<host>/ in alphabetical order (main.yml before vault.yml), any variable defined in vault.yml overrides the placeholder in main.yml at runtime.

Folder Layout:

```txt
playbooks/
└── windows/
    ├── audit_kb_cve_2026_142748.yml
    ├── ping_hosts.yml
    └── host_vars/
        ├── win01/
             └── main.yml
        │   └── vault.yml
        ├── win02/
        │   └── vault.yml
        └── win03/
            └── vault.yml
```
Create the local vault.yml on ansiblectr01 with the real credentials for that host and encrypt it with .vault/pass_wind.txt:

```bash
# Our linux vault file pass
ansiblectr01
pwd

/home/azureuser

cat .vault_pass.txt

nano .vault_pass_wind.txt
# enter a password


# view it
cat .vault_pass_wind.txt

# create the file
mkdir -p playbooks/windows/host_vars/aveva01/

# or pull it from git

# now we can encrypt our windows user password with our vault password
cd ~/ansible-io-ot-lab
EDITOR=nano ansible-vault create --vault-password-file ~/.vault_pass_wind.txt playbooks/windows/host_vars/aveva01/vault.yml


# edit
EDITOR=nano ansible-vault edit --vault-password-file ~/.vault_pass_wind.txt playbooks/windows/host_vars/aveva01/vault.yml



```

Use correct passsword, example is the main.yml


```yml

---
# Version: 1.0.0
# Description: Encrypted WinRM credentials for aveva01.
ansible_user: ansible_user_win
ansible_password: "change-to-password"
```

Check crypt


```bash
head -n 1 playbooks/windows/host_vars/aveva01/vault.yml

$ANSIBLE_VAULT;1.1;AES256
```


Run ping_hosts.yml against inventory/hosts_windows.ini using --vault-password-file ~/.vault_pass_wind.txt

```bash
cd ~/ansible-io-ot-lab
ansible-playbook -i inventory/hosts_windows.ini playbooks/windows/ping_hosts.yml --vault-password-file ~/.vault_pass_wind.txt
```

Result


```console
PLAY [Verify Connectivity Across Purdue Lab Nodes] *********************************************************************

TASK [Ping all inventory hosts] ****************************************************************************************
Sunday 13 December 2026  12:14:44 +0000 (0:00:00.030)       0:00:00.030 *******
ok: [aveva01]

PLAY RECAP *************************************************************************************************************
aveva01                    : ok=1    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0


TASKS RECAP ************************************************************************************************************
Sunday 13 December 2026  12:14:48 +0000 (0:00:03.682)       0:00:03.712 *******
===============================================================================
Ping all inventory hosts ---------------------------------------------------------------------------------------- 3.68s

PLAYBOOK RECAP *********************************************************************************************************
Playbook run took 0 days, 0 hours, 0 minutes, 3 seconds
```

Run audit_kb_cve_2026_142748.yml against inventory/hosts_windows.ini using --vault-password-file ~/.vault_pass_wind.txt

```bash
ansible-playbook -i inventory/hosts_windows.ini playbooks/windows/audit_kb_cve_2026_142748.yml --vault-password-file ~/.vault_pass_wind.txt
```

### host_vars

So we used host_vars, how does ansible know what is what?


You do not explicitly reference host_vars inside your playbook. Ansible automatically matches each host_vars/<hostname>/ folder to the exact host name defined in your inventory file:

* for example, aveva01, win01, win02, or win03


How Ansible Matches host_vars Across Multiple Hosts:

* Inventory hostname key: When Ansible runs a play against a host such as aveva01 in inventory/hosts_windows.ini, it automatically looks for a directory named host_vars/aveva01/ (and/or a file named host_vars/aveva01.yml) relative to your playbook directory (playbooks/windows/) or inventory/project root.
  
* No playbook changes required: Your playbook stays generic using standard variables like ansible_user, ansible_password, or custom host variables—Ansible injects only aveva01's variables when running tasks on aveva01, win02's variables on win02, and so on.

* Multiple files in one host folder: Inside host_vars/aveva01/, Ansible loads files alphabetically (main.yml, then vault.yml), and later files override earlier ones if both define the same variable name.



## playbooks/windows/ping_hosts.yml

```bash

--syntax-check 

--check

--diff

--limit

--vault-password-file ~/.vault_pass_wind.txt


cd ~/ansible-io-ot-lab

ansible-playbook -i inventory/hosts_windows.ini playbooks/windows/ping_hosts.yml --vault-password-file ~/.vault_pass_wind.txt

```



## playbooks/windows/audit_kb_cve_2026_142748.yml

```bash

--syntax-check 

--check

--diff

--limit

--vault-password-file ~/.vault_pass_wind.txt


cd ~/ansible-io-ot-lab

ansible-playbook -i inventory/hosts_windows.ini playbooks/windows/audit_kb_cve_2026_142748.yml --vault-password-file ~/.vault_pass_wind.txt

```


## playbooks/windows/deploy_zabbix_agent2_to_windows.yml

```bash

--syntax-check 

--check

--diff

--limit

--vault-password-file ~/.vault_pass_wind.txt


cd ~/ansible-io-ot-lab

ansible-playbook -i inventory/hosts_windows.ini playbooks/windows/deploy_zabbix_agent2_to_windows.yml --vault-password-file ~/.vault_pass_wind.txt

```

## deploy kb manual TODO

## playbooks/windows/deploy_kb.yml TODO

```bash

--syntax-check 

--check

--diff

--limit

--vault-password-file ~/.vault_pass_wind.txt


cd ~/ansible-io-ot-lab

ansible-playbook -i inventory/hosts_windows.ini playbooks/windows/ --vault-password-file ~/.vault_pass_wind.txt

```








