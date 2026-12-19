# Ansible vault



## Table of contents

- [Ansible vault](#ansible-vault)
  - [Table of contents](#table-of-contents)
  - [Protecting sensitive data with Ansible vault](#protecting-sensitive-data-with-ansible-vault)
  - [Two Clean Options for Windows VS Code](#two-clean-options-for-windows-vs-code)
  - [Step-by-Step Option 2 Test](#step-by-step-option-2-test)
  - [What to Expect on Future Pulls From Windows Edits](#what-to-expect-on-future-pulls-from-windows-edits)
- [Enterprise Role Layout With Vault in Git](#enterprise-role-layout-with-vault-in-git)
  - [Set Up and Verify vars/main.yml + Encrypted vars/vault.yml](#set-up-and-verify-varsmainyml--encrypted-varsvaultyml)
  - [Example with vault](#example-with-vault)
  - [Add vars/main.yml to .gitignore so it stays untracked permanently](#add-varsmainyml-to-gitignore-so-it-stays-untracked-permanently)
  - [Applying This Pattern to Production Roles (MySQL / Zabbix)](#applying-this-pattern-to-production-roles-mysql--zabbix)
## Protecting sensitive data with Ansible vault

https://docs.ansible.com/projects/ansible/latest/vault_guide/index.html


## Two Clean Options for Windows VS Code

Option 1 — VS Code Remote - SSH to ansiblectr01 (Recommended): 
* Install Microsoft's Remote - SSH extension in VS Code on Windows, 
* open ~/ansible-io-ot-lab on ansiblectr01, 
* and edit, encrypt (ansible-vault), test (--syntax-check), 
* and git push from one window without needing WSL or local Linux tools.

Option 2 — Keep Editing Locally on Windows, Encrypt Only `vars/main.yml` on `ansiblectr01`:
- Put non-secret variables in `defaults/main.yml` (referencing `{{ vault_... }}` variable names) in Windows VS Code.
- Push to Git.
- Create or edit the encrypted `vars/main.yml` file on `ansiblectr01` via SSH.
- Because `vars/main.yml` is encrypted locally on `ansiblectr01`, your Windows VS Code edits to `defaults/main.yml` and playbooks do not collide with plaintext secrets.

## Step-by-Step Option 2 Test

1. Create the test role files in Windows VS Code and push to Git:
In VS Code on Windows, create `playbooks/linux/test/roles/vault_test/defaults/main.yml` and `playbooks/test/test_vault_option2.yml` (referencing `{{ vault_test_secret_value }}` without putting any real secret in Git).

playbooks/linux/test/roles/vault_test/defaults/main.yml:

```yml
# Version: 1.0.0
# Description: Non-secret defaults for vault_test role
---
vault_test_greeting: "Hello from Option 2 test"
vault_test_secret: "{{ vault_test_secret_value }}"
```

playbooks/test/test_vault_option2.yml

```yml
# Version: 1.0.0
# Description: Verify encrypted vars/vault.yml works with defaults/main.yml
---
- name: Test Option 2 Ansible Vault workflow
  hosts: localhost
  connection: local
  gather_facts: false
  roles:
    - vault_test
  tasks:
    - name: Print combined default and vaulted values
      ansible.builtin.debug:
        msg: "{{ vault_test_greeting }} | Secret length: {{ vault_test_secret | length }}"

```

Commit and push both files to GitHub from Windows VS Code.

2. Pull on ansiblectr01 and create a local vault password file




```bash
cd ~/ansible-io-ot-lab
git pull origin main
printf '%s\n' 'your-vault-passwoord-goes-here' > ~/.vault_pass.txt
chmod 600 ~/.vault_pass.txt

# your valut pass in now at cd ~  or home directory
cd ..
# or
cd ~

ls -lah
cat .vault_pass.txt
# you see the password
```

3. Create the encrypted vars/vault.yml file on ansiblectr01:

Create roles/vault_test/vars/vault.yml directly on ansiblectr01 using ansible-vault create so it is encrypted from the start.

```bash
cd ~/ansible-io-ot-lab
git pull origin main

# we do not have this on github, so we must create it for the test on ansiblectr01
mkdir -p playbooks/linux/test/roles/vault_test/vars

# make file
nano playbooks/linux/test/roles/vault_test/vars/main.yml
```

Enter this line inside the editor that opens, save, and exit:

```yml
vault_test_secret_value: "your-app-password-goes-here"
```

Verify it

```bash

cat playbooks/linux/test/roles/vault_test/vars/main.yml

```


1. Encrypt vars/vault.yml in place using ~/.vault_pass.txt

```bash
cd ~/ansible-io-ot-lab
ansible-vault encrypt --vault-password-file ~/.vault_pass.txt playbooks/linux/test/roles/vault_test/vars/main.yml

Encryption successful

# verify
head -n 1 playbooks/linux/test/roles/vault_test/vars/main.yml

$ANSIBLE_VAULT;1.1;AES256
```

4. Run syntax check and execute test_vault_option2.yml

```bash
cd ~/ansible-io-ot-lab

ansible-playbook -i inventory/hosts_azure.ini playbooks/test/test_vault_option2.yml --vault-password-file ~/.vault_pass.txt --syntax-check

ansible-playbook -i inventory/hosts_azure.ini playbooks/test/test_vault_option2.yml --vault-password-file ~/.vault_pass.txt
```

Result

```console

ansible-playbook -i inventory/hosts_azure.ini playbooks/test/test_vault_option2.yml --vault-password-file ~/.vault_pass.txt --syntax-check

playbook: playbooks/test/test_vault_option2.yml

ansible-playbook -i inventory/hosts_azure.ini playbooks/test/test_vault_option2.yml --vault-password-file ~/.vault_pass.txt

PLAY [Test Option 2 Ansible Vault workflow] ********************************************************

TASK [Print combined default and vaulted values] ***************************************************
Tuesday 08 December 2026  18:21:17 +0000 (0:00:00.014)       0:00:00.014 ******
ok: [localhost] => {
    "msg": "Hello from Option 2 test | Secret length: 12"
}

PLAY RECAP *****************************************************************************************
localhost                  : ok=1    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0


TASKS RECAP ****************************************************************************************
Tuesday 08 December 2026  18:21:17 +0000 (0:00:00.041)       0:00:00.056 ******
===============================================================================
Print combined default and vaulted values --------------------------------------------------- 0.04s

PLAYBOOK RECAP *************************************************************************************
Playbook run took 0 days, 0 hours, 0 minutes, 0 seconds

```


## What to Expect on Future Pulls From Windows Edits


```bash
git status
On branch main
Your branch is up to date with 'origin/main'.

Untracked files:
  (use "git add <file>..." to include in what will be committed)
        playbooks/linux/test/roles/vault_test/vars/

nothing added to commit but untracked files present (use "git add" to track)

git ls-files playbooks/linux/test/roles/vault_test/vars/main.yml
```


# Enterprise Role Layout With Vault in Git

```txt
roles/<role_name>/
├── defaults/
│   └── main.yml        # Non-secret defaults (edited in Windows VS Code, pushed to Git)
├── vars/
│   ├── main.yml        # Non-secret role vars / example placeholders (edited in Windows VS Code, pushed to Git)
│   └── vault.yml       # Ansible Vault encrypted file ($ANSIBLE_VAULT;1.1;AES256, only on host where ansible runs)
├── tasks/
│   └── main.yml        # Role tasks, including ansible.builtin.include_vars for vault.yml
├── handlers/
│   └── main.yml        # Handlers (edited in Windows VS Code, pushed to Git)
└── templates/
    └── *.j2            # Jinja2 templates (edited in Windows VS Code, pushed to Git)

```

## Set Up and Verify vars/main.yml + Encrypted vars/vault.yml

If you previously had a local-only vars/main.yml on ansiblectr01 before pulling the tracked version from GitHub, remove or back it up first so git pull origin main can merge cleanly:

```bash
ssh ansiblectr01
cd ~/ansible-io-ot-lab
rm playbooks/linux/test/roles/vault_test/vars/main.yml
```

1. Put non-secret or example variables in vars/main.yml:

In Windows VS Code, create playbooks/linux/test/roles/vault_test/vars/main.yml with non-secret or placeholder values and push to main:

```yml
# Version: 1.0.0
# Description: Non-secret role variables and example placeholders

vault_test_greeting: "Hello from enterprise role vars"
vault_test_secret_value: "change-me-example-value"
```

2. Load vars/vault.yml inside role tasks so it overrides vars/main.yml:

Playbook-level vars_files: loads before role variables, so vars/main.yml would override it. Load vault.yml inside playbooks/linux/test/roles/vault_test/tasks/main.yml using ansible.builtin.include_vars so the encrypted secret overrides change-me-example-value during role execution.

playbooks/linux/test/roles/vault_test/tasks/main.yml:

```yml
# Version: 1.0.0
# Description: Load encrypted vault.yml to override example variables
---
- name: Load encrypted vault variables
  ansible.builtin.include_vars:
    file: vault.yml
```

playbooks/test/test_vault_option2.yml:

```yml
# Version: 1.0.0
# Description: Load role defaults, vars/main.yml, and encrypted vars/vault.yml
---
- name: Test role vars/main.yml with encrypted vars/vault.yml
  hosts: localhost
  connection: local
  gather_facts: false
  roles:
    # this calls vault_test/tasks/main.yml
    # calling vault_test under roles: is the trigger that runs roles/vault_test/tasks/main.yml 
    # (after Ansible has already auto-loaded defaults/main.yml and vars/main.yml).
    - vault_test
  tasks:
    - name: Print combined values
      ansible.builtin.debug:
        msg: "{{ vault_test_greeting }} | Secret length: {{ vault_test_secret | length }}"

   # this is just for show
    - name: Print combined values string
      ansible.builtin.debug:
        msg: "{{ vault_test_greeting }} | Secret string: {{ vault_test_secret }}"
```

3. Commit and push these changes to GitHub from Windows VS Code.

Create and encrypt vars/vault.yml on ansiblectr01:

```bash
cd ~/ansible-io-ot-lab
git pull origin main

# Create encrypted vault.yml directly with ~/.vault_pass.txt
EDITOR=nano ansible-vault create --vault-password-file ~/.vault_pass.txt playbooks/linux/test/roles/vault_test/vars/vault.yml

# Or edit an existing encrypted vault.yml
EDITOR=nano ansible-vault edit --vault-password-file ~/.vault_pass.txt playbooks/linux/test/roles/vault_test/vars/vault.yml
```

Inside nano, enter the secret under the same variable name as vars/main.yml, save (Ctrl+O, Enter), and exit (Ctrl+X)

```yml
---
vault_test_secret_value: "your-app-password-goes-here-08.12.2026"
```

Verify the encrypted file header and ciphertext:

```bash
head -n 1 playbooks/linux/test/roles/vault_test/vars/vault.yml
cat playbooks/linux/test/roles/vault_test/vars/vault.yml
```


Run syntax check and execute test_vault_option2.yml:

```bash
cd ~/ansible-io-ot-lab
ansible-playbook -i inventory/hosts_azure.ini playbooks/linux/test/test_vault_option2.yml --vault-password-file ~/.vault_pass.txt --syntax-check


ansible-playbook -i inventory/hosts_azure.ini playbooks/linux/test/test_vault_option2.yml --vault-password-file ~/.vault_pass.txt

ansible-playbook -i inventory/hosts_azure.ini playbooks/linux/test/test_vault_option2.yml --ask-vault-pass

```

Result

```console
PLAY [Test role vars/main.yml with encrypted vars/vault.yml] ***************************************

TASK [vault_test : Load encrypted vault variables] *************************************************
Tuesday 08 December 2026  18:58:16 +0000 (0:00:00.023)       0:00:00.023 ******
ok: [localhost]

TASK [Print combined values] ***********************************************************************
Tuesday 08 December 2026  18:58:16 +0000 (0:00:00.038)       0:00:00.061 ******
ok: [localhost] => {
    "msg": "Hello from enterprise role vars | Secret length: 12"
}

TASK [Print combined values string] ****************************************************************
Tuesday 08 December 2026  18:58:16 +0000 (0:00:00.040)       0:00:00.102 ******
ok: [localhost] => {
    "msg": "Hello from enterprise role vars | Secret string: your-app-password-goes-here-08.12.2026"
}

PLAY RECAP *****************************************************************************************
localhost                  : ok=3    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0


TASKS RECAP ****************************************************************************************
Tuesday 08 December 2026  18:58:16 +0000 (0:00:00.021)       0:00:00.123 ******
===============================================================================
Print combined values ----------------------------------------------------------------------- 0.04s
vault_test : Load encrypted vault variables ------------------------------------------------- 0.04s
Print combined values string ---------------------------------------------------------------- 0.02s

PLAYBOOK RECAP *************************************************************************************
Playbook run took 0 days, 0 hours, 0 minutes, 0 seconds

```

## Example with vault

```bash
# 1. Non-interactive run using your password file (standard automated/CLI run)
ansible-playbook -i inventory/hosts_azure.ini playbooks/linux/deploy_zabbix_server_7.yml --vault-password-file ~/.vault_pass.txt

# 2. Interactive password prompt instead of ~/.vault_pass.txt
ansible-playbook -i inventory/hosts_azure.ini playbooks/linux/deploy_zabbix_server_7.yml --ask-vault-pass

# 3. Syntax check before running
ansible-playbook -i inventory/hosts_azure.ini playbooks/linux/deploy_zabbix_server_7.yml --vault-password-file ~/.vault_pass.txt --syntax-check

# 4. Dry run with diffs on a single host
ansible-playbook -i inventory/hosts_azure.ini playbooks/linux/deploy_zabbix_server_7.yml --vault-password-file ~/.vault_pass.txt --check --diff --limit zabbix01
```

## Add vars/main.yml to .gitignore so it stays untracked permanently

* Add **/vars/vault.yml to .gitignore: Committing **/vars/vault.yml to .gitignore prevents accidental git add / git push from ansiblectr01 and keeps git status clean.


```git
# Vault password file ans
.vault_pass.txt
vault.yml
```

* Back up vars/vault.yml and ~/.vault_pass.txt: Because neither file is stored in GitHub, include both in your control-node backup procedure so rebuilding ansiblectr01 does not require recreating secrets from scratch.
* 

## Applying This Pattern to Production Roles (MySQL / Zabbix)

1. Put non-secret settings and placeholder/example keys in `roles/<role>/defaults/main.yml` or `roles/<role>/vars/main.yml` in Windows VS Code and push to `main`.

2. Add an `ansible.builtin.include_vars` task (`file: vault.yml`) early in `roles/<role>/tasks/main.yml` (before tasks that use secret variables), and add `no_log: true` to tasks that handle sensitive credentials.

3. Pull on `ansiblectr01`, then create or edit `roles/<role>/vars/vault.yml` locally using `ansible-vault create` or `ansible-vault edit` with `--vault-password-file ~/.vault_pass.txt` (do not commit `vars/vault.yml` to Git).

4. Run `ansible-playbook` on `ansiblectr01` with `--vault-password-file ~/.vault_pass.txt` for both `--syntax-check` and execution.

