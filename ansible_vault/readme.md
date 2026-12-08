# Ansible vault



## Table of contents

- [Ansible vault](#ansible-vault)
  - [Table of contents](#table-of-contents)
  - [Protecting sensitive data with Ansible vault](#protecting-sensitive-data-with-ansible-vault)
  - [Two Clean Options for Windows VS Code](#two-clean-options-for-windows-vs-code)
  - [Step-by-Step Option 2 Test](#step-by-step-option-2-test)
## Protecting sensitive data with Ansible vault

https://docs.ansible.com/projects/ansible/latest/vault_guide/index.html


## Two Clean Options for Windows VS Code

Option 1 — VS Code Remote - SSH to ansiblectr01 (Recommended): 
* Install Microsoft's Remote - SSH extension in VS Code on Windows, 
* open ~/ansible-io-ot-lab on ansiblectr01, 
* and edit, encrypt (ansible-vault), test (--syntax-check), 
* and git push from one window without needing WSL or local Linux tools.

Option 2 — Keep Editing Locally on Windows, Encrypt Only vault.yml on ansiblectr01: 
* Put normal variables in defaults/main.yml (referencing {{ vault_... }} variable names) in Windows VS Code, 
* push to Git, 
* and only create/edit the encrypted vars/vault.yml file on ansiblectr01 via SSH. 
* Because vault.yml lives in its own file, your Windows VS Code edits never collide with it.

## Step-by-Step Option 2 Test

1. 1.Create the test role files in Windows VS Code and push to Git:In VS Code on Windows, create roles/vault_test/defaults/main.yml and playbooks/linux/test_vault_option2.yml (referencing {{ vault_test_secret }} without putting any real secret in Git).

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

# we do not have this on github, so we must create it for the test on ansiblectr01
mkdir -p playbooks/test/roles/vault_test/vars

EDITOR=nano ansible-vault create --vault-password-file ~/.vault_pass.txt playbooks/test/roles/vault_test/vars/vault.yml

# edit the file if needed

cd ~/ansible-io-ot-lab
EDITOR=nano ansible-vault edit --vault-password-file ~/.vault_pass.txt playbooks/test/roles/vault_test/vars/vault.yml
```

Enter this line inside the editor that opens, save, and exit:

```yml
vault_test_secret_value: "your-app-password-goes-here"
```

Verification: head -n 1 roles/vault_test/vars/vault.yml prints $ANSIBLE_VAULT;1.1;AES256.

```bash
head -n 1 test/roles/vault_test/vars/vault.yml

$ANSIBLE_VAULT;1.1;AES256
```

Cat it

```bash
cd /home/azureuser/ansible-io-ot-lab/test/roles/vault_test/vars

cat vault.yml
$ANSIBLE_VAULT;1.1;AES256
37303539376363663838656562346330303466343037356138626166653661626234653437343736
6133643038363363373632366231623433386638613063630a306433616166623835393439633038
35363034653565633864303261643763383533326635323761333131306165666138316438623166
6133626231613162350a323534396235336235303862333535386163323834363465353634643238
34643032616665303663623037353837663564373830306137616430636335373636343034613965
6437386435316439346631313431613138376431656436326433
```


4. Run syntax check and execute test_vault_option2.yml


Run --syntax-check and then execute the playbook from playbooks/linux/test/test_vault_option2.yml using ~/.vault_pass.txt.

```bash
cd ~/ansible-io-ot-lab
ansible-playbook -i inventory/hosts_azure.ini playbooks/test/test_vault_option2.yml --syntax-check
ansible-playbook playbooks/test/test_vault_option2.yml --vault-password-file ~/.vault_pass.txt
```
