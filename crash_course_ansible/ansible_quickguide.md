# Ansibel quickguide

## Table of content

- [Ansibel quickguide](#ansibel-quickguide)
  - [Table of content](#table-of-content)
  - [azure-ansibel quickguide back in 2023](#azure-ansibel-quickguide-back-in-2023)
  - [Ansible docs](#ansible-docs)
  - [Core Concepts](#core-concepts)
  - [Key Advantages](#key-advantages)
  - [Ansible Agentless Architecture Linux and Windows](#ansible-agentless-architecture-linux-and-windows)
  - [Essential Ansible concepts](#essential-ansible-concepts)
  - [Ansible ecosystem](#ansible-ecosystem)
    - [Ansible.Builtin (core)](#ansiblebuiltin-core)
    - [ansible.builtin.command vs shell When to Use Each?](#ansiblebuiltincommand-vs-shell-when-to-use-each)
    - [Prefer dedicated modules first whenever Ansible has one](#prefer-dedicated-modules-first-whenever-ansible-has-one)
    - [Discovering variables: facts and magic variables: ansible\_facts](#discovering-variables-facts-and-magic-variables-ansible_facts)
    - [Ansible Community](#ansible-community)
    - [Ansible Collection](#ansible-collection)
    - [Ansible Galaxy](#ansible-galaxy)
    - [How to Check and Install a Collection When You Only Have ansible-core](#how-to-check-and-install-a-collection-when-you-only-have-ansible-core)
  - [Getting Started with Ansible: A Beginner’s Guide](#getting-started-with-ansible-a-beginners-guide)
  - [Install ansible-core and basic collections](#install-ansible-core-and-basic-collections)
  - [Inventory](#inventory)
  - [SSH key-based authentication](#ssh-key-based-authentication)
  - [Configuration file ansible.cfg](#configuration-file-ansiblecfg)
    - [host\_key\_checking ansible.cfg](#host_key_checking-ansiblecfg)
  - [Ansible Ad-hoc commands](#ansible-ad-hoc-commands)
  - [Sample Ansible setup](#sample-ansible-setup)
  - [Logging Ansible output](#logging-ansible-output)
  - [Enable Native Logging](#enable-native-logging)
    - [OS-Level Auditing](#os-level-auditing)
    - [Get progress output, timestamps, and real-time visibility into long-running Ansible playbooks.](#get-progress-output-timestamps-and-real-time-visibility-into-long-running-ansible-playbooks)
    - [Verify yaml](#verify-yaml)
  - [Playbooks --check with --diff and or --limit and or --syntax-check and or --vvv](#playbooks---check-with---diff-and-or---limit-and-or---syntax-check-and-or---vvv)
  - [Semaphore UI](#semaphore-ui)
  - [10 habits of great Ansible users](#10-habits-of-great-ansible-users)
    - [8. Understand the serial keyword for rolling updates](#8-understand-the-serial-keyword-for-rolling-updates)
- [Development with Ai tips for Ansible Workflow](#development-with-ai-tips-for-ansible-workflow)
- [Playbook Keywords](#playbook-keywords)
  - [Playbook Recommended Naming Convention](#playbook-recommended-naming-convention)
  - [failed\_when, Most of the time, you should not set it](#failed_when-most-of-the-time-you-should-not-set-it)
  - [changed\_when is used on command, shell, or conditional checks](#changed_when-is-used-on-command-shell-or-conditional-checks)
  - [check\_mode: false vs check\_mode: true is default](#check_mode-false-vs-check_mode-true-is-default)
- [Ansible vault](#ansible-vault)
  - [How to test and understand sys admin](#how-to-test-and-understand-sys-admin)
  - [Ansible test in Azure](#ansible-test-in-azure)
  - [Testing Strategies “how can I best integrate testing with Ansible playbooks?”](#testing-strategies-how-can-i-best-integrate-testing-with-ansible-playbooks)
- [Getting started with Ansible Learn Linux TV](#getting-started-with-ansible-learn-linux-tv)
- [Quickguide for IT OT LAB Basic 101](#quickguide-for-it-ot-lab-basic-101)
  - [ping\_hosts.yml](#ping_hostsyml)
  - [get\_linux\_version.yml](#get_linux_versionyml)
    - [Ansible module return Values](#ansible-module-return-values)
      - [1. Official Module Docs (ansible-doc CLI or Web)](#1-official-module-docs-ansible-doc-cli-or-web)
      - [2. Print the Entire Registered Variable at Runtime](#2-print-the-entire-registered-variable-at-runtime)
  - [configure\_apt\_proxy.yml](#configure_apt_proxyyml)
  - [verify\_firewall\_isolation.yml](#verify_firewall_isolationyml)
  - [update\_apt.yml](#update_aptyml)
  - [mount\_datadrive\_check.yml](#mount_datadrive_checkyml)
  - [mount\_datadrive\_for\_mysql\_azure\_collections.yml](#mount_datadrive_for_mysql_azure_collectionsyml)
  - [deploy\_mysql\_for\_zabbix.yml](#deploy_mysql_for_zabbixyml)

## azure-ansibel quickguide back in 2023

Testing and learning Ansibel with Azure

* Create vms linux and windows
* Playbook roles, When to turn a playbook into a role
* Semaphore UI
* mariadb, wordpress, apache, grafana etc
* Lots of gold here

* https://github.com/spawnmarvel/azure-ansible


## Ansible docs

https://docs.ansible.com/projects/ansible/latest/getting_started/index.html

## Core Concepts

* Control Node: The machine where Ansible is installed and commands are executed.

* Managed Nodes: The target servers, network devices, or VMs managed by Ansible.

* Inventory: A text file (INI or YAML) listing managed hosts grouped by environment or function.

* Playbook: A YAML file containing a sequence of plays and tasks that define the desired system state.

* Modules: Built-in Python scripts executed on targets to perform specific actions (e.g., package installation, file editing, service management).

* Roles: Modular, reusable directory structures for organizing playbooks, variables, and tasks.

## Key Advantages

* Agentless Architecture: Eliminates the need to maintain background daemons or agents on target systems.

* Declarative Language: Written in human-readable YAML focusing on what state the system should be in rather than how to achieve it.

* Idempotency: Tasks can run repeatedly without changing the system state if the desired outcome is already present.

## Ansible Agentless Architecture Linux and Windows

* On Linux, Ansible connects via SSH, authenticates using SSH keys or passwords, and transfers small Python modules to the /tmp directory on the target system. It executes those modules using the target's Python interpreter to apply the desired configuration, retrieves the JSON result, and automatically removes the temporary script files.

* On Windows, Ansible connects over WinRM (Windows Remote Management) or WinSSHD, authenticates using NTLM, Kerberos, or CredSSP, and executes PowerShell scripts or .NET code directly in memory. Results are captured in JSON format and returned to the control node without leaving persistent software behind.

## Essential Ansible concepts

https://developers.redhat.com/learning/learn:ansible:foundations-ansible/resource/resources:essential-ansible-concepts

## Ansible ecosystem

https://docs.ansible.com/ecosystem.html

### Ansible.Builtin (core)

ansible-core is the lightweight execution engine plus a small set of built-in modules (ansible.builtin.*, such as file, copy, template, systemd, service, command, shell, mount, stat, debug). It runs playbooks, manages inventory, handles variables/vaults, and executes tasks.

* https://docs.ansible.com/projects/ansible/latest/collections/ansible/builtin/index.html

### ansible.builtin.command vs shell When to Use Each?

Prefer ansible.builtin.command first when running a single binary with arguments (resolvectl status, ls /etc/netplan, grep 'DNS=' /etc/systemd/resolved.conf) and you do not need shell features.

Use ansible.builtin.shell when you need pipes (resolvectl status | grep 'Current DNS Server'), output redirection, && / || shell logic, or shell-side expansion that is awkward to express in Jinja2 or dedicated modules.

* Keep ansible.builtin.shell on tasks containing | (like resolvectl status | grep 'Current DNS Server')
* Keep ansible.builtin.command on single-command tasks without pipes.

### Prefer dedicated modules first whenever Ansible has one 

Prefer dedicated modules first whenever Ansible has one (ansible.builtin.package_facts, ansible.builtin.apt, ansible.builtin.copy, ansible.builtin.lineinfile, ansible.builtin.template, ansible.builtin.service), reserving command and shell for checks or operations without a clean module equivalent.


### Discovering variables: facts and magic variables: ansible_facts

```yml
---
# Version: 1.1.1
# Author: aspen
# Description: Gathers and displays Linux distribution, release version, and kernel details using modern ansible_facts syntax.

- name: Gather and Display Linux Version and Kernel Information
  hosts: ot_nodes:idmz_nodes
  # if gatheer_facts is set to true, ansible will automatically collect system information (facts) about the target hosts before executing any tasks. 
  # This includes details like the operating system, distribution, version, and other relevant information.
  # so that we can access ansible_facts.distribution, ansible_facts.distribution_version, and ansible_facts.distribution_release in the debug task.
  gather_facts: true
  become: false
  tasks:
    - name: Get kernel architecture details via facts
      ansible.builtin.debug:
        msg: "The OS {{ ansible_facts['os_family'] }}"
```

If you have already created an inventory and configured working SSH credentials, you can see the ‘raw’ information for any host in your inventory by running this ad-hoc ansible command at the command line:

```bash

azureuser@ansiblectr01:~/

ansible-io-ot-lab$ ansible -i inventory/hosts_azure.ini zabbix01 -m ansible.builtin.setu
```

https://docs.ansible.com/projects/ansible/latest/playbook_guide/playbooks_vars_facts.html

### Ansible Community

A bundled package containing ansible-core along with a curated collection of standard community modules.

https://docs.ansible.com/projects/ansible/latest/collections/community/index.html

### Ansible Collection

Ansible collections are modular packages that add extra modules, roles, plugins, and documentation for specific technologies outside ansible-core—such as community.general (for parted and many OS utilities), ansible.posix (for sysctl, mount extras, firewalld/posix tasks), azure.azcollection, or network/hypervisor collections.

* https://docs.ansible.com/collections.html

* https://docs.ansible.com/projects/ansible/latest/collections/index.html

### Ansible Galaxy

Ansible Galaxy (galaxy.ansible.com): The public hub/registry where authors publish community collections and roles so you can search for them and download them.

ansible-galaxy CLI tool (included with ansible-core): The command-line tool that fetches, lists, and installs collections. You don't have to pull from the public Galaxy website if you use local .tar.gz archives, internal Git repos, or a local cache/mirror.

### How to Check and Install a Collection When You Only Have ansible-core

```bash
# (Successful run: prints a table or list of installed collections; if community.general is not listed, you need to install it before using community.general.parted.)
ansible-galaxy collection list

# Install the collection (online via Galaxy or from a local .tar.gz file):
# From Galaxy:
ansible-galaxy collection install community.general

# Or from a pre-downloaded archive:
ansible-galaxy collection install ./community-general-*.tar.gz

# How to Install community.general just the collection and not all
# Install from Ansible Galaxy (if your control node has outbound Galaxy access)
ansible-galaxy collection install community.general

# Or install from a local .tar.gz file (if installing offline / via local cache):
ansible-galaxy collection install ./community-general-*.tar.gz

```

## Getting Started with Ansible: A Beginner’s Guide

https://docs.ansible.com/projects/ansible-core/2.13/getting_started/index.html


## Install ansible-core and basic collections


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

What requirements.yml does separately: requirements.yml (and Semaphore's requirements.yml_collection.md5 / requirements.yml_role.md5 tracking) is for extra collections or roles downloaded via ansible-galaxy beyond what apt already installed.

## Inventory

```bash
mkdir mkdir ansible-it-ot-lab
cd ansible-it-ot-lab
mkdir inventory
cd inventory
touch hosts.ini
```

## SSH key-based authentication

```bash
azureuser@ansiblectr01

# choose you host
ssh-keygen -f '/home/azureuser/.ssh/known_hosts' -R '10.68.68.6'

ssh-keygen -t rsa -b 4096 -N "" -f ~/.ssh/id_rsa

ls -la ~/.ssh/id_rsa.pub

# Copy Public Key to Target Node
ssh-copy-id -i ~/.ssh/id_rsa.pub azureuser@10.68.68.6

# Now try logging into the machine, with:
# ssh login with key no pass
ssh azureuser@10.68.68.6

# and check to make sure that only the key(s) you wanted were added.
```

## Configuration file ansible.cfg

Certain settings in Ansible are adjustable with a configuration file (ansible.cfg). The stock configuration should be sufficient for most users, but there may be reasons you would want to change them.

You can generate an Ansible configuration file, ansible.cfg, that lists all default settings as follows:

```bash
$ ansible-config init --disabled > ansible.cfg

```

Include available plugins to create a more complete Ansible configuration as follows:

```bash
Include available plugins to create a more complete Ansible configuration as follows:
```

https://docs.ansible.com/projects/ansible/latest/installation_guide/intro_configuration.html#configuration-file

### host_key_checking ansible.cfg

```ini
[defaults]
host_key_checking = False

```

| Approach                      | Best For                                                                                | How to Configure                                                                                                                                                                                                             |
| :---------------------------- | :-------------------------------------------------------------------------------------- | :--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Accept-New (Recommended)**  | Dynamic data centers where VMs/servers are frequently spun up and torn down             | Keep `host_key_checking = True` and set `ssh_args = -o StrictHostKeyChecking=accept-new` in `ansible.cfg`. It auto-accepts brand-new servers on first boot while still blocking any unexpected key changes on existing ones. |
| **Pre-populated known_hosts** | Static, long-lived bare-metal or VM infrastructure                                      | Keep `host_key_checking = True` and scan/inject host keys into `~/.ssh/known_hosts` during your initial server provisioning pipeline (e.g., via Terraform, Kickstart, or cloud-init).                                        |
| **Disabled (`False`)**        | Isolated lab/test networks or disposable environments rebuilt from scratch on every run | Set `host_key_checking = False` in `ansible.cfg` or via environment variables to completely bypass host key verification.                                                                                                    |



## Ansible Ad-hoc commands

https://docs.ansible.com/projects/ansible/latest/command_guide/intro_adhoc.html

## Sample Ansible setup

* By default, if you have a roles/ folder sitting in the same directory as your playbook (e.g., playbook.yml and roles/my_role/), Ansible automatically finds and uses the roles there

This layout organizes most tasks in roles, with a single inventory file for each environment and a few playbooks in the top-level directory:

https://docs.ansible.com/projects/ansible/latest/tips_tricks/sample_setup.html

## Logging Ansible output

https://docs.ansible.com/projects/ansible/latest/reference_appendices/logging.html

## Enable Native Logging

* Remove vars_prompt and shell appends: Keep your playbooks fully idempotent and automated.

* Enable Native Logging: If you want a local file log on the control node or managed nodes for debugging, configure Ansible's global callback or log output in ansible.cfg rather than writing manual tasks:

The file /opt/ansible/automation.log is located locally on the Ansible control node (ansiblectr01), not on the remote managed nodes (zabbix01, zabbix02, or mysql01).

If Ansible hasn't created the file yet, it is usually because the /opt/ansible directory does not exist or the executing user (master) lacks write permissions to /opt/ansible. You can create it and set ownership on the control node with:

```bash

sudo mkdir -p /opt/ansible
sudo chown master:master /opt/ansible

# run to confirm the directory exists and is owned by your user.
ls -ld /opt/ansible
```

```ini
[defaults]
log_path = /opt/ansible/automation.log
```

### OS-Level Auditing

OS-Level Auditing: For package installations and system modifications, Linux already maintains authoritative logs in /var/log/apt/history.log, /var/log/dpkg.log, and the system journal (journald), which can be collected by Zabbix or forwarded to a log aggregator (like Loki).


### Get progress output, timestamps, and real-time visibility into long-running Ansible playbooks.

Yes, you can easily get progress output, timestamps, and real-time visibility into long-running Ansible playbooks. When managing systems over network connections or executing time-consuming software updates and deployments, having visibility into task duration prevents terminal guessing and helps isolate bottlenecks.

1. Enable Native Task Timestamps (Community Callback Plugin)

```ini
[defaults]
callbacks_enabled = profile_tasks, timer
```

2. Print Timestamps via Custom Tasks or Debug Messages

If you want explicit timestamps printed in real time before or during long-running tasks (like large package upgrades or database indexing), you can use the ansible.builtin.debug module combined with the built-in ansible_date_time facts:

```yml
- name: Announce start of long running upgrade with timestamp
      ansible.builtin.debug:
        msg: "Starting package upgrade at {{ ansible_date_time.time }}"
```

### Verify yaml

https://www.yamllint.com/

## Playbooks --check with --diff and or --limit and or --syntax-check and or --vvv

Combine --check with --diff to see a before-and-after text comparison of any configuration files that would be modified.


```bash
ansible-playbook playbook.yml --check

ansible-playbook playbook.yml --check --diff
# To safely run a check or dry-run update across your nodes using Ansible limits, you can use Ansible's --check flag combined with --limit. This allows you to inspect what changes would occur without actually writing any packages to disk.
ansible-playbook -i inventory/hosts.ini playbooks/update_apt.yml --limit mysql01 --check

# when all works out on each one, you can run all or just one and one
ansible-playbook -i inventory/hosts.ini playbooks/update_apt.yml --limit mysql01

# syntax check, If the playbook has valid YAML formatting and correct Ansible structure, the command returns the playbook path and exits with return code 0
ansible-playbook -i inventory/hosts.ini playbooks/mount_datadrive.yml --syntax-check

# verbose
ansible-playbook -i inventory/hosts.ini playbooks/mount_datadrive.yml --limit mysql01 --check -vvv
```

## Semaphore UI

Semaphore UI gives your team one self-hosted place to run, share, schedule, secure, and audit operational workflows.

Use Semaphore UI with Ansible, Terraform, OpenTofu, Terragrunt, Bash, PowerShell, and Python, while keeping your automation in Git and your existing toolchain intact.

* https://semaphoreui.com/


## 10 habits of great Ansible users

Whether you're writing playbooks, maintaining inventory, or executing tasks, here are 10 things to keep in mind as you implement enterprise-wide automation:

1. Use version control
2. Use whitespace and comments
3. Give variables unique and meaningful names
4. Use roles to keep playbooks well-organized
5. Troubleshoot on execution
6. Use block syntax
7. Use a separate inventory file for staging and production
### 8. Understand the serial keyword for rolling updates
9. Use native modules when possible
10. Keep debugging messages clean


https://www.redhat.com/en/blog/10-great-ansible-practices



# Development with Ai tips for Ansible Workflow

1. Check all modules used, if it suggest ansible.builtin.apt or community.general.parted, verify it in docs.
2. Add versioning to the playbook, for tracking.
3. Get a second opinion
4. Use Combine --check with --diff to see a before-and-after text comparison of any configuration files that would be modified.

AI doesn't replace Ansible expertise — it amplifies it. The engineer who understands both Ansible and AI capabilities will be 3-5x more productive than either alone.


The 2026 AI + Ansible Workflow

1. Human defines intent → "Deploy app v2.5 with zero downtime"
2. AI generates draft playbook → First pass, maybe 80% correct
3. Human reviews + fixes → Security, idempotency, edge cases
4. ansible-lint validates → Catches deprecated patterns
5. Molecule tests → Runs against test infrastructure
6. Human approves → Merge to main
7. AAP executes → With AI monitoring for anomalies

ref https://www.ansiblepilot.com/articles/how-ai-is-changing-ansible-automation-2026-guide

# Playbook Keywords

These are the keywords available on common playbook objects. Keywords are one of several sources for configuring Ansible behavior. See Controlling how Ansible behaves: precedence rules for details on the relative precedence of each source.

## Playbook Recommended Naming Convention

https://docs.ansible.com/projects/ansible/latest/reference_appendices/playbooks_keywords.html

Use <verb>_<domain_or_target>[_<scope>].yml in lowercase snake_case:

deploy_<service>_<target>.yml for installing and configuring a workload (for example, deploy_zabbix_server.yml).

configure_<component>.yml for setting options, proxies, mounts, or network state (for example, configure_apt_proxy.yml).

audit_<target>.yml or check_<target>.yml for read-only inspection and verification playbooks that do not modify state.

verify_<control>.yml for testing security, connectivity, or isolation rules (for example, verify_firewall_isolation.yml).

Keep experiments out of playbooks/: Move temporary scripts, role-comparison drafts, or one-off checks into a playbooks/experiments/ or playbooks/adhoc/, playbooks/test/ folder, or delete them once merged.

```bash
azureuser@ansiblectr01:~/ansible-io-ot-lab/playbooks$ ls
```
Result

```console
audit_dns_and_network.yml     check_mysql_avaliable.yml       deploy_mysql_zabbix.yml   ping_hosts.yml
audit_firewall_isolation.yml  check_mysql_zabbix_auth.yml     deploy_zabbix_server.yml  roles
audit_linux_version.yml       configure_apt_proxy.yml         experiments               test
check_mount_disks.yml         configure_mysql_mount_disk.yml  fix_mysql_permission.yml  update_linux_vms.yml
```


## failed_when, Most of the time, you should not set it

In Ansible, failed_when lets you override the default rule that a task fails only when its return code is non-zero or the module reports failed: true. Most of the time, you should not set failed_when at all—Ansible's default failure handling is usually what you want.

| `failed_when` Pattern                   | Behavior                                                                                                                            | Typical Use Cases                                                                                                                                                                 | Avoid On                                                                                         |
| :-------------------------------------- | :---------------------------------------------------------------------------------------------------------------------------------- | :-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :----------------------------------------------------------------------------------------------- |
| **Omitted (default)**                   | Fails only when return code is non-zero or the module reports `failed: true`.                                                       | Standard tasks where Ansible's default error handling should stop the play on failure.                                                                                            | -                                                                                                |
| **`failed_when: false`**                | Prevents task failure even when return code is non-zero or an error message appears; you inspect the registered output yourself.    | State probes where "not found / not initialized" returns exit code 1 or 2 (such as checking if a Zabbix schema exists on `mysql01` before importing), or optional/cleanup checks. | Installation, copy, `apt`, or schema-import tasks where silent failure would leave broken state. |
| **`failed_when: <condition>` / `true`** | Forces task failure when the condition matches (such as when exit code is 0, but output shows an error or missing expected result). | Commands returning exit code 0 despite error text/missing output, or precondition checks (such as verifying `/data` is mounted or `mysql01` is reachable before schema import).   | -                                                                                                |

## changed_when is used on command, shell, or conditional checks

In Ansible, changed_when lets you override whether a task counts as having modified the target system (changed: true vs. changed: false). Built-in modules like apt, copy, and template already detect changes on their own, so you usually only set changed_when on command, shell, or conditional checks.


| `changed_when` Pattern          | Behavior                                                                                                                                    | Typical Use Cases                                                                                                                            |
| :------------------------------ | :------------------------------------------------------------------------------------------------------------------------------------------ | :------------------------------------------------------------------------------------------------------------------------------------------- |
| **Omitted (default)**           | Built-in modules (`apt`, `copy`, `template`) auto-detect changes; `command`/`shell` usually report `changed: true` when executed.           | Standard module tasks or simple `command`/`shell` tasks without special change rules.                                                        |
| **`changed_when: false`**       | Forces `changed: false` so repeated runs do not falsely report `changed=1`.                                                                 | Read-only checks and diagnostic commands (`resolvectl status \| grep ...`, `grep 'DNS=' ...`, `ls /etc/netplan`, `systemctl is-active ...`). |
| **`changed_when: <condition>`** | Marks `changed: true` only when the boolean expression evaluates to true (for example, `result.rc == 0` or `"'Updated' in result.stdout"`). | `command` or `shell` tasks that sometimes modify state and sometimes do not, or when driving `notify:` handlers accurately.                  |

## check_mode: false vs check_mode: true is default

| Setting                 | Behavior During `--check` Run                                   | Behavior During Normal Run (no `--check`) | Typical Use                                                                                      |
| :---------------------- | :-------------------------------------------------------------- | :---------------------------------------- | :----------------------------------------------------------------------------------------------- |
| **`check_mode: false`** | Executes for real on the target host and can modify state       | Executes for real as normal               | Enforcing directory ownership/permissions (`file`) or gathering live state needed by later tasks |
| **`check_mode: true`**  | Simulates only - does not apply real changes (module-dependent) | Executes for real as normal               | Dry-run previews where you do not want the task to touch the system during `--check`             |

Yes—when a later task depends on real state or registered output from an earlier command or shell task (or a real directory/mount check), skipping that earlier task in --check mode can cause a downstream failure or undefined variable error.

# Ansible vault

As you deploy MySQL databases and Zabbix integrations, your playbooks and inventory will require sensitive data such as database root passwords, API tokens, and Windows administrator credentials.

```bash
# If you are currently in your project root (~/ansible-io-ot-lab), you do not need to cd into the playbooks directory. 
# Running the command from the root ensures Ansible finds the correct path to your role's defaults file.

/home/azureuser/ansible-io-ot-lab

cat playbooks/roles/mysql/defaults/main.yml

```
Before

```yml
---
# Version: 1.0.0
# Description: Default variables for MySQL role deployment.

mysql_root_password: "SecureLabRootPassword123!-Thisisnotused"
zabbix_password: "ZabbixSecurePassword123!-Thisisnotused"
mysql_bind_address: "0.0.0.0"
mysql_port: 3306
```

```bash

/home/azureuser/ansible-io-ot-lab
/home/azureuser/ansible-io-ot-lab/playbooks

ansible-vault encrypt roles/mysql/defaults/main.yml

# the vault password you musy keep secure and it can be used in semaphore UI
New Vault password:
Confirm New Vault password:
Encryption successful

```


After

```bash

cat playbooks/roles/mysql/defaults/main.yml
$ANSIBLE_VAULT;1.1;AES256
63393062633438373536613463316434373865356133323332303263613237313563666266313033
6133653233623463646134306462303963333939313063640a613436646633396333306261313866
66666131386365646266626162633335356339316564616431396161646261366531353433316530
6361373939396139330a343137396631363339633164373965313639633664613162663565353639
33626132653961653330356661626163323232653735643761616236623562323934643936616465
65666633383037656436373434303735323635323033633436336465616237643237626165663932
34646263323036393666303230343465393134663838356466653831353738393231346135653735
30336439376266353739323936616161336262656333303437316131356130623032383935303236
33336636346230633262343339376439633462616335386564656463663533666338653462613631
32613066626663393366386239376130636430343531346462303564366362333338356337306337
32313063633931336635383335343139333030303233666439366437653733363065323135383733
65613231303039616439353837653738383661313136613865653435373836666132323565363066
39336638653733303862356366386338666338623365326239353666623634373762636431363439
65356130343031393333336131383962303562363535666261363964376661323832663662633565
353036623963353066626436643963303062

```

Run a playbook

```bash

ansible-playbook -i inventory/hosts_azure.ini playbooks/login_mysql_user_zabbix.yml --ask-vault-password
Vault password:
```


## How to test and understand sys admin

1. Do things manually first on linux, windows, network etc
2. Then understand them and document
3. Then automate last


## Ansible test in Azure

This may not be the same for kvm, hyper-v and similar.

```bash

```


## Testing Strategies “how can I best integrate testing with Ansible playbooks?”

Many times, people ask, “how can I best integrate testing with Ansible playbooks?” There are many options. Ansible is actually designed to be a “fail-fast” and ordered system, therefore it makes it easy to embed testing directly in Ansible playbooks. In this chapter, we’ll go into some patterns for integrating tests of infrastructure and discuss the right level of testing that may be appropriate.

https://docs.ansible.com/projects/ansible/latest/reference_appendices/test_strategies.html

# Getting started with Ansible Learn Linux TV

1.  
2.  
3.  
4.  
5.  
6.  Writing ourfirst playbook 
7.  
8.   

https://www.youtube.com/watch?v=VANub3AhZpI&list=PLT98CRl2KxKEUHie1m24-wkyHpEsa4Y70&index=6

# Quickguide for IT OT LAB Basic 101

## ping_hosts.yml

Here we used ansible.builtin.ping

* https://docs.ansible.com/projects/ansible/latest/collections/ansible/builtin/ping_module.html

```yml
---
---
# Version: 1.0.1
# Author: aspen
# Description: Ping validation playbook with privilege escalation explicitly disabled

- name: Verify Connectivity Across Purdue Lab Nodes
  # This playbook is designed to validate the connectivity of all nodes in the Purdue lab environment
  # by performing a simple ping test. It targets the 'ot_nodes' and 'idmz_nodes' groups, 
  # ensuring that each host is reachable and responsive. 
  # The playbook is configured to run without gathering facts or escalating privileges, 
  # making it lightweight and efficient for connectivity checks.
  hosts: ot_nodes:idmz_nodes
  # Gathering facts is disabled to speed up the playbook execution since we only need to check connectivity.
  # Gathering facts is used to collect information about the remote hosts, 
  # but it is not necessary for this playbook's purpose.
  gather_facts: false
  # Become is set to false, to ensure that the playbook does not attempt to escalate privileges 
  # on the remote hosts, as pinging does not require elevated permissions.
  become: false
  tasks:
    - name: Ping all inventory hosts
      # The ansible.builtin.ping module is used to test connectivity to the remote hosts. 
      # It sends a simple ping request and expects a pong response, 
      # confirming that the host is reachable and responsive.
      ansible.builtin.ping:
```


## get_linux_version.yml

Here we used:

* ansible.builtin.command
* ansible.builtin.debug


We also used some new ansible keyword 

* register: uname_output
* changed_when: false
* {{ inventory_hostname }}

Ansible uses Jinja2 templating to enable dynamic expressions and access to variables and facts.

```yml
---
# Version: 1.1.1
# Author: aspen
# Description: Gathers and displays Linux distribution, release version, and kernel details using modern ansible_facts syntax.

- name: Gather and Display Linux Version and Kernel Information
  hosts: ot_nodes:idmz_nodes
  # if gatheer_facts is set to true, ansible will automatically collect system information (facts) about the target hosts before executing any tasks. 
  # This includes details like the operating system, distribution, version, and other relevant information.
  # so that we can access ansible_facts.distribution, ansible_facts.distribution_version, and ansible_facts.distribution_release in the debug task.
  gather_facts: true
  become: false
  tasks:
    - name: Get kernel architecture details via uname
      # Use the command module to run 'uname -a' and capture the output
      ansible.builtin.command: uname -a
      # Register the output to a variable for later use
      register: uname_output
      # Indicate that this task does not change the system state
      changed_when: false

    - name: Display distribution, release version, and kernel info
      # Use the debug module to print the gathered information in a structured format
      # inventory_hostname we can use since we have gathered facts enabled, we can access ansible_facts for distribution and version details
      # inventory_hostname is jinja variable that represents the name of the current host being processed in the playbook. 
      # It is useful for displaying host-specific information in a multi-host playbook run.
      ansible.builtin.debug:
        msg: "{{ inventory_hostname }} is running {{ ansible_facts.distribution }} {{ ansible_facts.distribution_version }} (Codename: {{ ansible_facts.distribution_release }}) | Kernel: {{ uname_output.stdout }}"
```

Templating (Jinja2)

* https://docs.ansible.com/projects/ansible/latest/playbook_guide/playbooks_templating.html


### Ansible module return Values

Lets talk a bit more about

```yml
register: uname_output
```

Every Ansible module defines its own Return Values—the dictionary of keys and data stored inside your register variable (uname_output). Because different modules return different properties, you can find them in three places:


#### 1. Official Module Docs (ansible-doc CLI or Web)

Every module's documentation ends with a Return Values section listing every available key, its data type, and an example.

*

```bash
ansible-doc ansible.builtin.command

The ansible.builtin.command module takes the command name followed by a list of space-delimited arguments.
The given command will be executed on all selected nodes.

# and scroll down to RETURN VALUES:.
```


* In the web docs: Open the page for ansible.builtin.command (or whichever module you used) and scroll to the Return Values table at the bottom.

* https://docs.ansible.com/projects/ansible/latest/collections/ansible/builtin/index.html

![return](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/images/return.png)

#### 2. Print the Entire Registered Variable at Runtime

During development, pass var: uname_output to ansible.builtin.debug to dump the full structure returned by that specific task:


```yml
# Version: 1.0.0
# Description: Dumps all available return properties stored inside the registered uname_output variable.

- name: Inspect all properties of uname_output
  ansible.builtin.debug:
    var: uname_output
```


## configure_apt_proxy.yml

Here we used:

* ansible.builtin.copy

```yml
---
# Version: 1.0.3
# Author: aspen
# Description: Configures APT HTTP and HTTPS proxy settings for internal caching across nodes.

- name: Configure Internal APT Caching Proxy
  hosts: ot_nodes:idmz_nodes
  # become is set to true to allow the playbook to execute tasks with elevated privileges, 
  # which is necessary for modifying system configuration files like the APT proxy settings.
  become: true
  tasks:
    - name: Set APT Proxy configuration file
      ansible.builtin.copy:
        # Create or update the APT proxy configuration file with the specified content
        dest: /etc/apt/apt.conf.d/01proxy
        content: |
          Acquire::http::Proxy "http://10.68.68.4:3142/ubuntu/";
          Acquire::https::Proxy "http://10.68.68.4:3142/ubuntu/";
        owner: root
        group: root
        # Set the file permissions to read and write for the owner, and read-only for the group and others
        mode: '0644'
```

## verify_firewall_isolation.yml

Here we used:

* ansible.builtin.uri
* ansible.builtin.assert

We also used some new ansible keyword:

* failed_when: false

```yml
---
# Version: 1.2.0
# Author: aspen
# Description: Verifies network isolation by checking if managed nodes can reach www.google.com.

- name: Verify Internet Isolation on Managed Nodes
  hosts:  ot_nodes:idmz_nodes
  become: true
  gather_facts: false
  tasks:
    - name: Attempt connection to public internet destination
      ansible.builtin.uri:
        url: "https://www.google.com"
        timeout: 5
      register: internet_check
      # faling the task is expected if the host is properly isolated, 
      # so we don't want to fail the playbook here
      failed_when: false

    - name: Assert that external internet connection failed
      # Use the assert module to validate that the connection attempt to the public internet failed, 
      # indicating proper isolation.
      # assert module checks the condition specified in the 'that' parameter. 
      # If the condition evaluates to false, the task fails and displays the message defined in 'fail_msg'. 
      # If the condition is true, it displays the message in 'success_msg'.
      ansible.builtin.assert:
        that:
          - internet_check.status == -1 or internet_check.failed == true
        fail_msg: "SECURITY VIOLATION: Host was able to reach the public internet directly (Status: {{ internet_check.status | default('unknown') }})"
        success_msg: "Isolation verified: Host cannot reach the public internet directly."
```

## update_apt.yml

Here we used:

* ansible.builtin.apt

```yml
---
# Version: 1.2.0
# Author: aspen
# Description: Updates package cache, safely upgrades system packages, 
# and correctly displays change status and output details.

- name: Update and Upgrade System Packages
  hosts: ot_nodes:idmz_nodes
  become: true
  tasks:
    - name: Update apt repository cache
      ansible.builtin.apt:
        update_cache: true
        # Set cache_valid_time to 3600 seconds (1 hour) to avoid unnecessary updates 
        # if the cache is still valid
        cache_valid_time: 3600

    - name: Perform a safe upgrade of installed packages
      ansible.builtin.apt:
        # Use the 'upgrade' option with 'safe' to upgrade packages without removing any packages
        # or installing new ones
        upgrade: safe
      # Register the result of the upgrade operation to a variable for later use
      register: apt_upgrade_result

    - name: Display upgrade results summary
      ansible.builtin.debug:
        msg: >
          Host {{ inventory_hostname }} upgrade status:
          Changed: {{ apt_upgrade_result.changed }}
          Stdout output: {{ apt_upgrade_result.stdout_lines | default(['No output']) }}

```

## mount_datadrive_check.yml

Here we used:

*  ansible.builtin.shell

```yml
---
# Version: 1.0.1
# Author: aspen
# Description: This playbook checks the mount of a secondary data drive on VMs in the db_servers group.

- name: Check mount secondary data drive
  hosts: db_servers_mysql
  gather_facts: true
  tasks:
    - name: Gather block device information
      # Use the shell module to run 'lsblk' command to list block devices and their mount points
      ansible.builtin.shell: lsblk -o NAME,SIZE,FSTYPE,MOUNTPOINTS
      register: block_devices
      # Indicate that this task does not change the system state
      changed_when: false

    - name: Display available block devices
      ansible.builtin.debug:
        msg: "{{ block_devices.stdout_lines }}"
```

## mount_datadrive_for_mysql_azure_collections.yml

See playbook

## deploy_mysql_for_zabbix.yml

This is a big book with roles, see playbook

