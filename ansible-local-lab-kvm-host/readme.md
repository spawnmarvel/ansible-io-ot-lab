# kvm-host ansible-local-lab


## Table of content

- [kvm-host ansible-local-lab](#kvm-host-ansible-local-lab)
  - [Table of content](#table-of-content)
  - [Firewall](#firewall)
  - [FileZilla sftp for VSC local and copy](#filezilla-sftp-for-vsc-local-and-copy)
  - [qemu-system-x86\_64 and virsh](#qemu-system-x86_64-and-virsh)
  - [ssh and Virsh commands](#ssh-and-virsh-commands)



## Firewall

```bash
sudo iptables -S INPUT
-P INPUT ACCEPT
-A INPUT -p tcp -m multiport --dports 30000:31000 -m conntrack --ctstate NEW,ESTABLISHED -j ACCEPT
-A INPUT -p tcp -m tcp --dport 21 -m conntrack --ctstate NEW,ESTABLISHED -j ACCEPT
-A INPUT -p tcp -m tcp --dport 22 -m conntrack --ctstate NEW,ESTABLISHED -j ACCEPT
-A INPUT -j LIBVIRT_INP
```

## FileZilla sftp for VSC local and copy

* sftp://192.168.10.70
* username
* passsord
* 22

Do work:

* C:\giti2026\ansible-local-lab-kvm-host

Then copy to linux and run it.



![kvm-lab2.png](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/kvm-lab2.png)


## qemu-system-x86_64 and virsh

```bash
qemu-system-x86_64 --version
QEMU emulator version 10.2.1 (Debian 1:10.2.1+ds-1ubuntu3.4)
Copyright (c) 2003-2025 Fabrice Bellard and the QEMU Project developers


virsh version
Compiled against library: libvirt 12.0.0
Using library: libvirt 12.0.0
Using API: QEMU 12.0.0
Running hypervisor: QEMU 10.2.1

```

## ssh and Virsh commands 

```bash

ssh ansibleman@10.68.68.144

hostname

# ubuntu01, hostname was renamed, kvm name is still ubuntu2604-lab

# list domains
sudo virsh list

# start a domain
sudo virsh start ubuntu2604-lab

# get ip
sudo virsh domifaddr ubuntu2604-lab

# 10.68.68.144

# 1. Create baseline snapshot before test change
sudo virsh snapshot-create-as --domain ubuntu2604-lab --name pre-test --description "Before lab change"

# 30.12.2026
Domain snapshot pre-test created

# Do all kinds of stuff

# 2. Revert VM to baseline snapshot
sudo virsh snapshot-revert --domain ubuntu2604-lab --snapshotname pre-test
```