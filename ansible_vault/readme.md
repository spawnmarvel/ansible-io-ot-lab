# Ansible vault



## Table of contents

- [Ansible vault](#ansible-vault)
  - [Table of contents](#table-of-contents)
  - [Protecting sensitive data with Ansible vault](#protecting-sensitive-data-with-ansible-vault)
  - [Two Clean Options for Windows VS Code](#two-clean-options-for-windows-vs-code)
  - [Step-by-Step Option 2 Test](#step-by-step-option-2-test)
  - [What to Expect on Future Pulls From Windows Edits](#what-to-expect-on-future-pulls-from-windows-edits)
  - [Add vars/main.yml to .gitignore so it stays untracked permanently](#add-varsmainyml-to-gitignore-so-it-stays-untracked-permanently)
  - [Enterprise Role Layout With Vault in Git](#enterprise-role-layout-with-vault-in-git)
  - [Set Up and Verify vars/main.yml + Encrypted vars/vault.yml](#set-up-and-verify-varsmainyml--encrypted-varsvaultyml)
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
In VS Code on Windows, create `playbooks/test/roles/vault_test/defaults/main.yml` and `playbooks/test/test_vault_option2.yml` (referencing `{{ vault_test_secret_value }}` without putting any real secret in Git).

playbooks/test/roles/vault_test/defaults/main.yml:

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

```

3. Create the encrypted vars/vault.yml file on ansiblectr01:

Create roles/vault_test/vars/vault.yml directly on ansiblectr01 using ansible-vault create so it is encrypted from the start.

```bash
cd ~/ansible-io-ot-lab
git pull origin main

# we do not have this on github, so we must create it for the test on ansiblectr01
mkdir -p playbooks/test/roles/vault_test/vars

# make file
nano playbooks/test/roles/vault_test/vars/main.yml
```

Enter this line inside the editor that opens, save, and exit:

```yml
vault_test_secret_value: "your-app-password-goes-here"
```

Verify it

```bash

cat playbooks/test/roles/vault_test/vars/main.yml

```


1. Encrypt vars/vault.yml in place using ~/.vault_pass.txt

```bash
cd ~/ansible-io-ot-lab
ansible-vault encrypt --vault-password-file ~/.vault_pass.txt playbooks/test/roles/vault_test/vars/main.yml

Encryption successful

# verify
head -n 1 playbooks/test/roles/vault_test/vars/main.yml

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
        playbooks/test/roles/vault_test/vars/

nothing added to commit but untracked files present (use "git add" to track)

git ls-files playbooks/test/roles/vault_test/vars/main.yml
```

## Add vars/main.yml to .gitignore so it stays untracked permanently

Add **/vars/main.yml to .gitignore and push .gitignore so Git ignores local role vars/main.yml files across pulls and status checks

## Enterprise Role Layout With Vault in Git

```txt
roles/<role_name>/
├── defaults/
│   └── main.yml        # Non-secret defaults (edited in Windows VS Code, pushed to Git)
├── vars/
│   ├── main.yml        # Non-secret role vars (edited in Windows VS Code, pushed to Git)
│   └── vault.yml       # Ansible Vault encrypted file ($ANSIBLE_VAULT;1.1;AES256, safe in Git)
├── tasks/
│   └── main.yml        # Role tasks (edited in Windows VS Code, pushed to Git)
├── handlers/
│   └── main.yml        # Handlers (edited in Windows VS Code, pushed to Git)
└── templates/
    └── *.j2            # Jinja2 templates (edited in Windows VS Code, pushed to Git)
```

## Set Up and Verify vars/main.yml + Encrypted vars/vault.yml

If you did the first step above, then remove themain.yml that was only on ansiblectr01.


```bash
ansiblectr01
cd anisble-io-ot-lab

rm playbooks/test/roles/vault_test/vars/main.yml
```

1. 1.Put non-secret or example variables in vars/main.yml:

Create the folder playbooks/roles/vault_test/vars/main.yml local vsc

Edit playbooks/test/roles/vault_test/vars/main.yml in Windows VS Code with non-secret or placeholder values and push to main.

```yml
# Version: 1.0.0
# Description: Non-secret role variables and example placeholders
---
vault_test_greeting: "Hello from enterprise role vars"
vault_test_secret_value: "change-me-example-value"
```

2. Load vars/vault.yml in the playbook or role tasks:

Reference vars/vault.yml in playbooks/test/test_vault_option2.yml via vars_files (or inside tasks/main.yml via ansible.builtin.include_vars) so the encrypted file loads and overrides vault_test_secret_value.


```bash
# Version: 1.0.0
# Description: Load role defaults, vars/main.yml, and encrypted vars/vault.yml
---
- name: Test role vars/main.yml with encrypted vars/vault.yml
  hosts: localhost
  connection: local
  gather_facts: false
  vars_files:
    - roles/vault_test/vars/vault.yml
  roles:
    - vault_test
  tasks:
    - name: Print combined values
      ansible.builtin.debug:
        msg: "{{ vault_test_greeting }} | Secret length: {{ vault_test_secret | length }}"
```

3. Create and encrypt vars/vault.yml on ansiblectr01

```bash
cd ~/ansible-io-ot-lab
git pull origin main


EDITOR=nano ansible-vault create --vault-password-file ~/.vault_pass.txt playbooks/test/roles/vault_test/vars/vault.yml

# edit it

EDITOR=nano ansible-vault edit --vault-password-file ~/.vault_pass.txt playbooks/test/roles/vault_test/vars/vault.yml
```

Inside nano, enter the secret under the same variable name as vars/main.yml, save (Ctrl+O, Enter), and exit (Ctrl+X):

```yml
---
vault_test_secret_value: "your-app-password-goes-here"
```

Verify it

```bash
head -n 1 playbooks/test/roles/vault_test/vars/vault.yml

$ANSIBLE_VAULT;1.1;AES256

cat playbooks/test/roles/vault_test/vars/vault.yml

$ANSIBLE_VAULT;1.1;AES256
36396362333465626638356164323934383664353836306638646235633439353861623163336166
3134663532633263303263373032626439326462636337370a386133653962623335613466363536
61333065316435326564313231623935663736663031643034626561353439323266376432656363
3634343035616438660a393564343337336663393239333539343863623363616233303064656564
65646631303061653235623132636435303638613637616634626131326565393138356532653033
6634313939653537333662326163633936366262316563386630
```


4. Run syntax check and execute test_vault_option2.yml

```bash
cd ~/ansible-io-ot-lab
ansible-playbook -i inventory/hosts_azure.ini playbooks/test/test_vault_option2.yml --vault-password-file ~/.vault_pass.txt --syntax-check
ansible-playbook -i inventory/hosts_azure.ini playbooks/test/test_vault_option2.yml --vault-password-file ~/.vault_pass.txt
```

Result
```console
PLAY [Test role vars/main.yml with encrypted vars/vault.yml] ***************************************

TASK [Print combined values] ***********************************************************************
Tuesday 08 December 2026  18:49:44 +0000 (0:00:00.015)       0:00:00.015 ******
ok: [localhost] => {
    "msg": "Hello from enterprise role vars | Secret length: 23"
}

PLAY RECAP *****************************************************************************************
localhost                  : ok=1    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0


TASKS RECAP ****************************************************************************************
Tuesday 08 December 2026  18:49:45 +0000 (0:00:00.041)       0:00:00.056 ******
===============================================================================
Print combined values ----------------------------------------------------------------------- 0.04s

PLAYBOOK RECAP *************************************************************************************
Playbook run took 0 days, 0 hours, 0 minutes, 0 seconds
```

