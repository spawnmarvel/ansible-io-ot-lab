# Ansible stack in Azure Proof of Concept (PoC) for a IT/OT support department

Use Azure together with Ansible to build a POC for IT/OT Lab environment.

In this POC we use Azure so we can share a live demo from Azure simulating IT/OT environment.


The same lab was set up with:

KVM (for Kernel-based Virtual Machine) is a full virtualization solution for Linux on x86 hardware containing virtualization extensions (Intel VT or AMD-V). It consists of a loadable kernel module, kvm.ko, that provides the core virtualization infrastructure and a processor specific module, kvm-intel.ko or kvm-amd.ko.

Using KVM, one can run multiple virtual machines running unmodified Linux or Windows images. Each virtual machine has private virtualized hardware: a network card, disk, graphics adapter, etc.

KVM is open source software. The kernel component of KVM is included in mainline Linux, as of 2.6.20. The userspace component of KVM is included in mainline QEMU, as of 1.3. 

* https://github.com/spawnmarvel/kvm-lab/tree/main
/etc/netplan
From here on and out, we only focus on:

1. Azure Bicep Infrastructure as Code (IaC) tool
2. Ansible Infrastructure as Code (IaC) tool
3. POC for IT/OT support department with a datacenter
4. Deploy monitoring stack
5. Do day 2 operations as easy as posible for Linux and Windows

---


Notes and tips is marked:

> [!NOTE]  
> Highlights information that users should take into account, even when skimming.


> [!TIP]
> Optional information to help a user be more successful.

---


> [!NOTE]  
> First note:
> Names for the playbooks may change throughout this tutorial.
---

<details>
<summary>BG: Background</summary>

Things that we need to investgate and test is marked with bg and a number, bg information can be found in the bg folder.

In Bg we do the following:

1. Do the job manually
2. Understand the case and document
3. Then apply automation with playbooks.

</details>

## Table of content
- [Ansible stack in Azure Proof of Concept (PoC) for a IT/OT support department](#ansible-stack-in-azure-proof-of-concept-poc-for-a-itot-support-department)
  - [Table of content](#table-of-content)
- [1. Ansible for Infrastructure as Code Overview](#1-ansible-for-infrastructure-as-code-overview)
    - [Tools to automate data center](#tools-to-automate-data-center)
    - [What Can Be Automated in a Data Center?](#what-can-be-automated-in-a-data-center)
  - [Business leaders: The benefits of Infrastructure as Code (IaC)](#business-leaders-the-benefits-of-infrastructure-as-code-iac)
    - [Conclusion](#conclusion)
    - [Red Hat Ansible Automation Platform delivers on high ROI expectations](#red-hat-ansible-automation-platform-delivers-on-high-roi-expectations)
  - [Introduction to Ansible IaC](#introduction-to-ansible-iac)
    - [Ansible is owned and sponsored by Red Hat](#ansible-is-owned-and-sponsored-by-red-hat)
  - [Ansible Topology Diagram](#ansible-topology-diagram)
  - [Why 10–30 VMs Is a Sweet Spot](#why-1030-vms-is-a-sweet-spot)
    - [Day-two support](#day-two-support)
- [Use case support department](#use-case-support-department)
  - [Introduction to scenario for a support department](#introduction-to-scenario-for-a-support-department)
    - [Team 1 and Team 2 scenario today with datacenter handover](#team-1-and-team-2-scenario-today-with-datacenter-handover)
    - [1. Topology for the future for a support department](#1-topology-for-the-future-for-a-support-department)
    - [2 What now and what about other departments?](#2-what-now-and-what-about-other-departments)
      - [Analysis by Department's](#analysis-by-departments)
        - [Network Team](#network-team)
        - [Hypervisor Team](#hypervisor-team)
        - [Cybersecurity Team](#cybersecurity-team)
    - [2.1 How to Coordinate Across Departments Without Stepping on Toes](#21-how-to-coordinate-across-departments-without-stepping-on-toes)
    - [2.2 Unified Infrastructure Automation](#22-unified-infrastructure-automation)
    - [Ansible and Red Hat models 🎩](#ansible-and-red-hat-models-)
    - [What You Can Do for Free 🆓](#what-you-can-do-for-free-)
    - [Where You Hit a Wall (The Trade-offs) 💸](#where-you-hit-a-wall-the-trade-offs-)
    - [The Bottom Line](#the-bottom-line)
- [2. Ansible Technical Information and Resources for learning](#2-ansible-technical-information-and-resources-for-learning)
    - [Ansible on Azure Microsoft (the POC lab)](#ansible-on-azure-microsoft-the-poc-lab)
    - [Ansible explained in 60 seconds youtube and other videos](#ansible-explained-in-60-seconds-youtube-and-other-videos)
  - [Learn Ansible?](#learn-ansible)
    - [Ansible.Builtin](#ansiblebuiltin)
    - [Ansible Collection Index](#ansible-collection-index)
    - [Semaphore UI for Ansible](#semaphore-ui-for-ansible)
    - [Official Ansible Documentation Portal](#official-ansible-documentation-portal)
    - [Ansible provides open-source automation that reduces complexity and runs everywhere.](#ansible-provides-open-source-automation-that-reduces-complexity-and-runs-everywhere)
    - [Introduction to Ansible Guide: Ansible Introduction \& Use Cases](#introduction-to-ansible-guide-ansible-introduction--use-cases)
    - [Red Hat Ansible Automation Platform Overview:](#red-hat-ansible-automation-platform-overview)
  - [Modules and scenarios](#modules-and-scenarios)
    - [This module is able to Download and install Windows update](#this-module-is-able-to-download-and-install-windows-update)
    - [This module is able to configure a FortiGate or FortiOS (FOS) device](#this-module-is-able-to-configure-a-fortigate-or-fortios-fos-device)
    - [Infrastructure-as-Code (IaC): Benefits And Best Practices Fortinet](#infrastructure-as-code-iac-benefits-and-best-practices-fortinet)
    - [How to automate devices using the Ansible CIP collection Rockwell Automation and Red Hat](#how-to-automate-devices-using-the-ansible-cip-collection-rockwell-automation-and-red-hat)
    - [Collection to manage Programmable Logic Controllers (PLC) via the Common Industrial Protocol (CIP).](#collection-to-manage-programmable-logic-controllers-plc-via-the-common-industrial-protocol-cip)
    - [Siemens automates communication security with Red Hat Ansible](#siemens-automates-communication-security-with-red-hat-ansible)
    - [Equinor Building and deploying with speed](#equinor-building-and-deploying-with-speed)
    - [BP modernizes infrastructure, introduces DevOps with self-service platform](#bp-modernizes-infrastructure-introduces-devops-with-self-service-platform)
    - [Ansible Network Examples](#ansible-network-examples)
    - [Ansible can configure and manage network switches from a wide variety of hardware vendors using specialized](#ansible-can-configure-and-manage-network-switches-from-a-wide-variety-of-hardware-vendors-using-specialized)
    - [Ansible can configure, provision, and manage several major hypervisors and virtualization platforms](#ansible-can-configure-provision-and-manage-several-major-hypervisors-and-virtualization-platforms)
    - [Octopus Deploy vs. Ansible at a Glance](#octopus-deploy-vs-ansible-at-a-glance)
- [3. Start IT/OT Lab (or demo)](#3-start-itot-lab-or-demo)
  - [Semaphore UI for Ansible after ansible cli demo](#semaphore-ui-for-ansible-after-ansible-cli-demo)
  - [Firewall and practical information](#firewall-and-practical-information)
  - [Whitelisted repo for ansiblectr01](#whitelisted-repo-for-ansiblectr01)
  - [Firewall Rule Matrix (Purdue / ISA-95 Architecture)](#firewall-rule-matrix-purdue--isa-95-architecture)
  - [Vnet and subnet](#vnet-and-subnet)
  - [VM's Azure Retirement of default outbound access: scope and impact](#vms-azure-retirement-of-default-outbound-access-scope-and-impact)
  - [Virtual machines in Rg-swc-ansiblestack-01](#virtual-machines-in-rg-swc-ansiblestack-01)
  - [Virtual machines in Rg-swc-vms-01](#virtual-machines-in-rg-swc-vms-01)
- [Ansible configuration POC](#ansible-configuration-poc)
  - [Create ansiblectr01 Subnet 1 (iDMZ / Management)](#create-ansiblectr01-subnet-1-idmz--management)
  - [Install Ansible on ansiblectr01](#install-ansible-on-ansiblectr01)
    - [Create folder structure](#create-folder-structure)
  - [Create zabbix01 Subnet 1 (iDMZ / Management)](#create-zabbix01-subnet-1-idmz--management)
  - [Populate folder structure and verify ssh](#populate-folder-structure-and-verify-ssh)
    - [Enable passwordless, secure SSH authentication and log on ansiblectr01 in /opt/ansible](#enable-passwordless-secure-ssh-authentication-and-log-on-ansiblectr01-in-optansible)
  - [Playbook linux ping\_hosts.yml](#playbook-linux-ping_hostsyml)
  - [Set up apt-cacher-ng and Apache on ansiblectr01](#set-up-apt-cacher-ng-and-apache-on-ansiblectr01)
    - [Allowed remote repositories](#allowed-remote-repositories)
      - [Scenario](#scenario)
  - [Playbook linux configure\_apt\_proxy.yml](#playbook-linux-configure_apt_proxyyml)
    - [Veriy manual update on zabbix01](#veriy-manual-update-on-zabbix01)
  - [Playbook linux update\_apt.yml with callbacks\_enabled = profile\_tasks, timer](#playbook-linux-update_aptyml-with-callbacks_enabled--profile_tasks-timer)
  - [Current vms](#current-vms)
- [Semaphore UI POC](#semaphore-ui-poc)
  - [Install Semaphore UI on ansiblectr01 with SQLite](#install-semaphore-ui-on-ansiblectr01-with-sqlite)
    - [We could do it with Ansible playbook also/ this is manual install to get to know it](#we-could-do-it-with-ansible-playbook-also-this-is-manual-install-to-get-to-know-it)
    - [Accessing Semaphore UI](#accessing-semaphore-ui)
    - [SSL/TLS Certificates](#ssltls-certificates)
    - [Apache in front of Semaphore for secure HTTPS access](#apache-in-front-of-semaphore-for-secure-https-access)
  - [Setup Ansible ansiblectr01 with Semaphore](#setup-ansible-ansiblectr01-with-semaphore)
  - [Playbooks linux Semaphore run](#playbooks-linux-semaphore-run)
    - [linux ping\_hosts.yml](#linux-ping_hostsyml)
    - [linux update\_apt.yml](#linux-update_aptyml)
- [2. Topology at this stage](#2-topology-at-this-stage)
- [Set up the rest of the stack](#set-up-the-rest-of-the-stack)
  - [Create mysql01 and zabbix02](#create-mysql01-and-zabbix02)
  - [No outbound to internet](#no-outbound-to-internet)
  - [Structure inventory/hosts.ini and align all configurations](#structure-inventoryhostsini-and-align-all-configurations)
    - [Add ssh keys for new hosts](#add-ssh-keys-for-new-hosts)
    - [Playbook linux yml update hosts and verify current templates](#playbook-linux-yml-update-hosts-and-verify-current-templates)
  - [Run linux ping\_hosts.yml Semaphore](#run-linux-ping_hostsyml-semaphore)
    - [Playbook Linux verify\_firewall\_isolation.yml](#playbook-linux-verify_firewall_isolationyml)
    - [Playbook Linux configure\_apt\_proxy.yml](#playbook-linux-configure_apt_proxyyml-1)
    - [Playbook Linux update\_apt.yml patch all hosts with one click](#playbook-linux-update_aptyml-patch-all-hosts-with-one-click)
  - [Playbook Configure a Dedicated Template per Host/Group (Recommended) in Semaphore](#playbook-configure-a-dedicated-template-per-hostgroup-recommended-in-semaphore)
  - [Semaphore statistic](#semaphore-statistic)
- [Playbooks with Ansible (Now we can really start)](#playbooks-with-ansible-now-we-can-really-start)
- [3. Topology at this stage](#3-topology-at-this-stage)
  - [Update inventory/host.ini](#update-inventoryhostini)
  - [Playbook get\_linux\_version.yml](#playbook-get_linux_versionyml)
  - [Playbook linux mount\_datadrive\_check.yml](#playbook-linux-mount_datadrive_checkyml)
- [Manually attach a data disk to a Linux VM UUID](#manually-attach-a-data-disk-to-a-linux-vm-uuid)
- [Playbook linux mount\_datadrive\_for\_mysql\_azure.yml (Azure spesific)](#playbook-linux-mount_datadrive_for_mysql_azureyml-azure-spesific)
  - [2 Add prompt before executing Step 3 ansible.builtin.pause](#2-add-prompt-before-executing-step-3-ansiblebuiltinpause)
      - [We can add prompts to semaphore later, let's continue cli](#we-can-add-prompts-to-semaphore-later-lets-continue-cli)
  - [3. Restart mysql01 and verify datadisk](#3-restart-mysql01-and-verify-datadisk)
  - [4. Run the mount\_datadrive\_for\_mysql\_azure.yml with boot step](#4-run-the-mount_datadrive_for_mysql_azureyml-with-boot-step)
    - [Re run the mount\_datadrive\_for\_mysql\_azure\_collections.yml](#re-run-the-mount_datadrive_for_mysql_azure_collectionsyml)
    - [The output from blkid and findmnt confirms that your storage configuration is working exactly as designed to handle Azure's device letter shuffling.](#the-output-from-blkid-and-findmnt-confirms-that-your-storage-configuration-is-working-exactly-as-designed-to-handle-azures-device-letter-shuffling)
- [Set up github integration on ansiblectr01 for git pull origin main](#set-up-github-integration-on-ansiblectr01-for-git-pull-origin-main)
- [Update Semaphore to use ansible-io-ot-lab and not io\_io\_lab folder](#update-semaphore-to-use-ansible-io-ot-lab-and-not-io_io_lab-folder)
- [Pause and inspect all playbooks with comments](#pause-and-inspect-all-playbooks-with-comments)
- [Introduction to Enterprise Ansible Scalability](#introduction-to-enterprise-ansible-scalability)
  - [1. Ansible Roles (Modular Structure)](#1-ansible-roles-modular-structure)
  - [2. Jinja2 Templates (.j2)](#2-jinja2-templates-j2)
  - [3. Handlers (Event-Driven Service Restarts)](#3-handlers-event-driven-service-restarts)
  - [4. Ansible Vault (Secure Secret Management)](#4-ansible-vault-secure-secret-management)
  - [5. Custom Facts and Block/Rescue Error Handling](#5-custom-facts-and-blockrescue-error-handling)
- [Let's start Enterprise Ansible Scalability](#lets-start-enterprise-ansible-scalability)
  - [Playbook deploy\_mysql\_zabbix\_8\_4.yml with Roles --check or limit or hosts:groups](#playbook-deploy_mysql_zabbix_8_4yml-with-roles---check-or-limit-or-hostsgroups)
    - [1 Role Directory Structure](#1-role-directory-structure)
    - [2. playbooks/deploy\_mysql\_avaliable.yml](#2-playbooksdeploy_mysql_avaliableyml)
    - [3. playbooks/deploy\_mysql\_zabbix\_8\_4.yml --limit mysql01 --check --diff](#3-playbooksdeploy_mysql_zabbix_8_4yml---limit-mysql01---check---diff)
      - [Check AppArmor Reload Task Is Triggered --limit mysql01 --check --diff](#check-apparmor-reload-task-is-triggered---limit-mysql01---check---diff)
      - [Verify mysql as root and zabbix via ssh on localhost](#verify-mysql-as-root-and-zabbix-via-ssh-on-localhost)
    - [4. playbooks/check\_mysql\_zabbix\_and\_admin\_auth.yml --limit mysql01 with var zabbix\_password](#4-playbookscheck_mysql_zabbix_and_admin_authyml---limit-mysql01-with-var-zabbix_password)
  - [playbooks/deploy\_mysql\_for\_zabbix.yml --limit mysql01 Ansible Vault](#playbooksdeploy_mysql_for_zabbixyml---limit-mysql01-ansible-vault)
    - [1. Encrypt Your Variables File (implemented)](#1-encrypt-your-variables-file-implemented)
      - [Option A: Interactive Prompt (Best for Manual Runs) --ask-vault-pass](#option-a-interactive-prompt-best-for-manual-runs---ask-vault-pass)
      - [Option B: Vault Password File (Best for Automation / CI/CD) implemented](#option-b-vault-password-file-best-for-automation--cicd-implemented)
      - [Configure Semaphore with a Vault Password](#configure-semaphore-with-a-vault-password)
- [Reboot mysql01 and verify all playbooks before install zabbix](#reboot-mysql01-and-verify-all-playbooks-before-install-zabbix)
  - [deploy\_mysql\_zabbix\_8\_4.yml information on multiple deploy bg1](#deploy_mysql_zabbix_8_4yml-information-on-multiple-deploy-bg1)
- [Azure IAC Bicep for Ansible lab](#azure-iac-bicep-for-ansible-lab)
- [Azure IaC: Removed all nodes and ran Bicep](#azure-iac-removed-all-nodes-and-ran-bicep)
  - [Test all current playbook 100% coverage](#test-all-current-playbook-100-coverage)
- [Playbook deploy\_zabbix.yml --check or limit --syntax-check](#playbook-deploy_zabbixyml---check-or-limit---syntax-check)
  - [Requirements zabbix 7.0 LTS](#requirements-zabbix-70-lts)
  - [test/deploy\_zabbix\_server\_no\_role\_no\_vault\_7.yml --check or limit --syntax-check using vars](#testdeploy_zabbix_server_no_role_no_vault_7yml---check-or-limit---syntax-check-using-vars)
  - [Use socat on ansiblectr01 (your jump/control host) and vist zabbix welcome](#use-socat-on-ansiblectr01-your-jumpcontrol-host-and-vist-zabbix-welcome)
    - [socat must be started every time](#socat-must-be-started-every-time)
  - [test/deploy\_zabbix\_server\_proxy\_no\_role\_no\_vault\_7.yml --check or limit --syntax-check using vars](#testdeploy_zabbix_server_proxy_no_role_no_vault_7yml---check-or-limit---syntax-check-using-vars)
  - [configure\_https\_apache2\_zabbix.yml --check or limit --syntax-check](#configure_https_apache2_zabbixyml---check-or-limit---syntax-check)
  - [deploy\_zabbix\_server\_7.yml --check or limit --syntax-check](#deploy_zabbix_server_7yml---check-or-limit---syntax-check)
  - [deploy\_zabbix\_server\_proxy\_7.yml --check or limit --syntax-check](#deploy_zabbix_server_proxy_7yml---check-or-limit---syntax-check)
- [Optimize Linux playbooks](#optimize-linux-playbooks)
- [Windows new project ansible-io-ot-lab-windows](#windows-new-project-ansible-io-ot-lab-windows)


# 1. Ansible for Infrastructure as Code Overview

We build data center's by hand, why not automate the job we already do?

Ansible is a free, open-source IT automation tool, written in Python and created by Red
Hat. You write instructions once in a file, and Ansible applies them to as many servers or devices as
you want.

### Tools to automate data center

The right automation tool depends on which part of the data center you want to automate—infrastructure provisioning, workload scheduling, networking, or physical facilities.

Infrastructure & Configuration Automation (IaC)

Infrastructure as Code (IaC) tools automate provisioning and managing servers, networks, and cloud resources through code. Common options include Terraform, OpenTofu, Pulumi, AWS CloudFormation, AWS CDK, Azure Bicep / ARM, and Ansible


Multi-Cloud & General Provisioning

* Terraform: Declarative tool using HashiCorp Configuration Language (HCL) across major cloud providers and on-premises environments.
* OpenTofu: Open-source fork of Terraform under the Linux Foundation with HCL compatibility and built-in state encryption.
* Pulumi: Defines infrastructure using general-purpose languages like TypeScript, Python, Go, and C#.

Cloud-Native Tools

* Azure Bicep & ARM Templates: Native Azure infrastructure templates, with Bicep offering a cleaner domain-specific language over JSON ARM templates.
* AWS CloudFormation & AWS CDK
* Google Cloud Deployment Manager

Configuration Management & Image Building

* Ansible: Agentless automation using YAML playbooks, widely used for configuring servers and deploying software after provisioning
* Puppet & Chef: Established configuration management tools for enforcing desired states and managing large-scale or complex environments.
* Packer: Builds pre-configured machine and container images for consistent deployments

Building a data center—whether on-premises bare-metal, a private cloud, or a virtual cloud data center—with Infrastructure as Code (IaC) requires layering different tools for provisioning, configuration, and state management.


![iac](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/iac.png)

### What Can Be Automated in a Data Center?

* https://www.aptlytech.com/data-center-automation/


## Business leaders: The benefits of Infrastructure as Code (IaC)

Infrastructure as Code is growing in importance for modern IT and business environments. Here's the benefits and limitations of adopting it at your organization.

Infrastructure as Code represents not just a technological advancement, but a cultural and organizational shift, empowering businesses to deploy and manage IT infrastructure platforms in faster and more efficient ways compared to traditional infrastructure management.


### Conclusion

Infrastructure as Code represents not just a technological advancement, but a cultural and organizational shift, empowering businesses to deploy and manage IT infrastructure platforms in faster and more efficient ways compared to traditional infrastructure management. 

The advantages are compelling: 

* increased stability during staff changes
* streamlined operations, 
* the agility to respond to market shifts 
* cost savings
* enhanced security
* improved collaboration
* and scalability for the future
  
While adopting IaC comes with its own set of challenges — such as:

* cultural adjustments
* learning curves
* risks associated with automation
* and initial financial outlay 

— these hurdles are outweighed by the long-term benefits of efficiency, reliability, and cost-effectiveness.

https://www.pluralsight.com/resources/blog/tech-operations/business-benefits-infrastructure-as-code-iac


### Red Hat Ansible Automation Platform delivers on high ROI expectations

In a world where organizations are continually asked to do more with less, IT leaders are always looking for new technologies and strategies that can help their teams become more agile and efficient. 

Doing so frees up time and resources that can be better used to deliver the essential technologies needed to drive business success.

https://www.redhat.com/en/blog/red-hat-ansible-automation-platform-delivers-high-roi-expectations

## Introduction to Ansible IaC


Ansible provides open-source automation that reduces complexity and runs everywhere. Using Ansible lets you automate virtually any task. Here are some common use cases for Ansible:

* Eliminate repetition and simplify workflows

* Manage and maintain system configuration

* Continuously deploy complex software

* Perform zero-downtime rolling updates

Ansible uses simple, human-readable scripts called playbooks to automate your tasks. You declare the desired state of a local or remote system in your playbook. Ansible ensures that the system remains in that state.

As automation technology, Ansible is designed around the following principles:

* Agent-less architecture

Low maintenance overhead by avoiding the installation of additional software across IT infrastructure.

* Simplicity

Automation playbooks use straightforward YAML syntax for code that reads like documentation. Ansible is also decentralized, using SSH with existing OS credentials to access remote machines.

* Scalability and flexibility

Easily and quickly scale the systems you automate through a modular design that supports a large range of operating systems, cloud platforms, and network devices.

* Idempotence and predictability

When the system is in the state your playbook describes, Ansible does not change anything, even if the playbook runs multiple times.


![how](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/how.png)

* https://docs.ansible.com/projects/ansible/latest/getting_started/introduction.html


### Ansible is owned and sponsored by Red Hat

It is not new and it is no AI, it is an IT automation tool.

* Original creator: Michael DeHaan released the first version in February 2012 and co-founded AnsibleWorks, Inc. (later Ansible, Inc.) in 2013.
* Red Hat acquisition: Red Hat announced its acquisition of Ansible, Inc. in October 2015.
* IBM acquisition: 
  
IBM acquired Red Hat in 2019, making IBM the ultimate parent company while Red Hat continues to manage and sponsor Ansible's open-source project and commercial Ansible Automation Platform

https://www.redhat.com/en/technologies/management/ansible


## Ansible Topology Diagram

```txt
+-----------------------------------------------------------------------+
|                           CONTROL NODE                                |
|  (e.g., Linux control host / execution environment)                   |
|                                                                       |
|  Inputs & State:        Execution Engine:       Plugins & Collections:  |
|  - Inventory (static/   - ansible /           - Connection plugins    |
|    dynamic hosts)         ansible-playbook      (ssh, winrm, psrp,    |
|  - Playbooks & Roles      - Fact gathering        local, network_cli)   |
|  - vars / group_vars /      (setup)           - Modules & API calls   |
|    host_vars / Vault      - Idempotency &     - Inventory & filter    |
|                             handlers              plugins             |
+-----------------------------------+-----------------------------------+
                                    |
        +---------------------------+---------------------------+
        | (SSH / ProxyJump)         | (WinRM / PSRP)            | (HTTPS / REST / SDK)
        v                           v                           v
+---------------+           +---------------+           +---------------+
| LINUX & UNIX  |           | WINDOWS       |           | CLOUD & APIS  |
| - Ubuntu/RHEL |           | - Windows     |           | - Azure, AWS, |
| - Debian/BSD  |           |   Server      |           |   GCP         |
| - VMs & bare  |           | - Active      |           | - VMware/KVM  |
|   metal       |           |   Directory   |           |   APIs        |
| (Python on    |           | (PowerShell   |           | - Monitoring/ |
|  target)      |           |  modules)     |           |   ticketing   |
+---------------+           +---------------+           +---------------+

        +---------------------------+---------------------------+
        | (SSH / network_cli / API) | (docker / podman / local) |
        v                           v                           v
+---------------+           +---------------+
| NETWORK & OT  |           | CONTAINERS &  |
| APPLIANCES    |           | LOCAL HOSTS   |
| - Switches,   |           | - Containers  |
|   routers,    |           | - Localhost   |
|   firewalls   |           |   tasks       |
| (Often no     |           |               |
|  Python on    |           |               |
|  appliance)   |           |               |
+---------------+           +---------------+
```


## Why 10–30 VMs Is a Sweet Spot

10 to 30 VMs and devices across network configuration, Proxmox or VMware VM provisioning, mixed Ubuntu and Windows management, and some switches and routers is a strong fit for Ansible. At that scale, manual clicks and one-off scripts get repetitive and error-prone, while Ansible gives you repeatable playbooks, inventory grouping, and consistent state without needing agents on target nodes.

* Ten to thirty nodes—plus a handful of switches and routers—is large enough that manual changes drift quickly, yet small enough that you can run playbooks cleanly against groups or batches (serial) with clear visibility.

* You can organize host and group variables (group_vars/ubuntu.yml, group_vars/windows.yml, group_vars/network.yml, and environment inventories) so differences between OSes, hypervisors, network gear, and subnets stay structured instead of copy-pasted.

### Day-two support

When a setup is built and maintained with Ansible instead of manual steps, day-two support and troubleshooting get much faster and less guesswork-heavy. Because this touches operations, handoffs, and incident response, here is a quick breakdown of what you gain.

Clearer System State & Faster Root-Cause Checks

* A single source of truth
* Repeatable checks and diffs
* Consistent logs and outputs

Easier Handoffs & Team Support

* Less "tribal knowledge": Support does not depend on remembering who built VM #12 or how a router interface was tweaked manually.
* Clearer specialization across teams: Network engineers, Linux/Windows admins, and virtualization owners can work cleanly within their own inventories, roles, and variables without stepping on each other's changes.
* Faster onboarding: New teammates can read structured playbooks and group_vars to understand the environment far faster than reading scattered notes or reverse-engineering live machines.

# Use case support department

We will show that other departments can effectively use Ansible also, but let's focus on day-2 operations, support, and maintenance.

Manual work for support with 10 virtual machines:

* Windows and Linux patching
* Installing software
* Fixing and checking vulnerabilities
* Adding new users
* Updating certificates
* Looking in wikis and documentation for doing the task
* Dependent on people

Ansible automation for support with 10 virtual machines:

* Repeatable Windows and Linux patching across all 10 VMs
* Consistent software installation from playbooks
* Repeatable vulnerability checks and fixes across targets
* Standardized user creation driven by variables
* Automated certificate updates and service reloads
* Playbooks and task names act as living documentation
* Less dependent on specific people with repeatable runs and clear logs

For those day-2 tasks across 10 VMs (patching, software installs, vulnerability checks/fixes, user creation, certificate updates, and skipping wiki lookups), Ansible typically saves 60% to 85%+ of hands-on engineering time on repeat runs:

🟢 Per-run hands-on time: Drops from roughly 30–90+ minutes manually across 10 VMs to a few minutes of playbook execution (plus any natural OS reboot/update wait time).

🟢 Wiki & lookup overhead: Saves 10–20 minutes per task because steps, flags, and variables live in version-controlled playbooks rather than being looked up and re-typed from memory.

🟢 Biggest payoff: Tasks done often (patching, adding users, rotating certs, checking/fixing vulnerabilities) pay back the playbook writing time within just a few runs.

![before2](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/before2.png)


## Introduction to scenario for a support department

🎯 Objectives & Key Highlights

* Multi-Zone Network Segregation: Isolates management tasks in an internal DMZ (iDMZ / Zone 2.5) from operational technology targets (OT / Zone 2.0) using Azure Network Security Groups (NSGs).

* Controlled Caching & Software Delivery: Implements an internal caching proxy (apt-cacher-ng) on the control node (ansiblectr01) to safely handle system packages, updates, and repository mirroring without exposing target nodes directly to the public internet.

* Modern Web Orchestration: Deploys Ansible Semaphore UI fronted by an Apache HTTPS reverse proxy with TLS termination for secure, role-based pipeline and playbook execution.

* Infrastructure as Code (IaC): MySQL, Zabbix Zabbix proxy, update Linux servers , etc,  and cross-platform configuration playbooks entirely through version-controlled automation.

* Multi-Platform Support: Orchestrates management routines across both modern Linux distributions (Ubuntu Server) and Windows Server targets using native Ansible execution modules.

🔄 Operational Scenario

1. Day 1 (Infrastructure Provisioning): The core infrastructure team provisions clean Ubuntu and Windows Server virtual machines within Azure following standard deployment templates.

2. Day 2 (Control Plane & Security Baseline): The automation team establishes ansiblectr01 as the central control node, configures secure SSH key-based authentication, sets up internal package caching, and deploys Semaphore UI.

3. Day 3 and Beyond (Day-2 Operations & Lifecycle Management): Routine maintenance, configuration enforcement, database storage provisioning, and targeted security patching (such as specific Windows KB updates) are executed reliably through automated playbooks with a single click.

### Team 1 and Team 2 scenario today with datacenter handover

Team 1:

* The datacenter build team manually provisions clean Ubuntu 26.04 and Windows Server VMs via GUI.
* Word documents, pdfs, excel, etc.

Team 2:

* Support department: Begins immediately after SAT / FAT for team 1.

![days](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/days.png)


### 1. Topology for the future for a support department

This is the final set up (ip may change but the concept is the same)

1. Team 1 can use Terraform / Ansible for network, firewall, provision servers, etc. for IaC
2. Team 2 will use Ansible for configuration management, install, montitoring, patching, etc. for IaC.

---

We add a controlnode vm (2 Cpu's, 6~8 GB Ram and 50GB OS disk) and that is where we do all the work from with Ansible IaC.

The rest stays the same.

![topology](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/topology2.png)

---

### 2 What now and what about other departments?

#### Analysis by Department's

##### Network Team

🟠 Why they should evaluate Ansible: 

Switches, routers, VLANs, interfaces, and firewall/security group policies suffer heavily from manual CLI drift and high-risk typos. Using Ansible collections (cisco.ios, cisco.nxos, arista.eos, junipernetworks.junos, fortinet.fortios, or community.network) lets network engineers standardize configs and back up or audit state across zones.

🟡 What they need to test: 

Read-only/check-mode state checks, VLAN or ACL changes in a non-production/lab segment, and safe rollback/out-of-band precautions so nobody risks locking out a device or breaking iDMZ/OT segmentation.

🟢 Expected payoff: 

Fewer configuration mismatches across network gear, faster troubleshooting when traffic fails between segments, and shared network facts/inventories for other teams.

##### Hypervisor Team

🟠 Why they should evaluate Ansible: 

Provisioning VMs, adjusting CPU/memory/disks, managing templates, and keeping hypervisor hosts consistent across Proxmox, VMware, Hyper-V, or KVM/Libvirt takes repetitive GUI work when scaling from a handful of VMs to dozens. Collections like community.proxmox, community.vmware / vmware.vmware, microsoft.hyperv, or community.libvirt let the hypervisor team standardize VM creation.

🟡 What they need to test: 

Cloning from baseline templates, attaching disks/networks consistently, and handing clean host details (IP, OS, role, zone) into inventory or downstream automation.

🟢 Expected payoff: 

Faster, uniform VM builds ("Day 1" handover) with fewer "snowflake" VMs and less back-and-forth during provisioning.


##### Cybersecurity Team

🟠 Why they should evaluate Ansible: 

Security teams often spend time checking baseline hardening, verifying patch posture, enforcing firewall/access rules, or remediating vulnerabilities across mixed Linux and Windows hosts. Ansible lets security teams turn checklists and compliance requirements into repeatable audit (--check) and remediation playbooks instead of manual spot-checks.

🟡 What they need to test: 

Non-disruptive compliance/drift checks, targeted vulnerability fixes or configuration hardening on test VMs, certificate/key handling practices, and audit logging/approval controls (such as through Semaphore UI or Git reviews).

🟢 Expected payoff: 

Continuous, verifiable baseline checks rather than one-off audits, faster remediation when a vulnerability is announced, and clear records of what changed and when.

### 2.1 How to Coordinate Across Departments Without Stepping on Toes

🟢 Keep clear ownership boundaries: Let hypervisor and network teams own provisioning and network/firewall layers, let security define baselines and guardrails, and let support/operations run day-2 maintenance and service playbooks within agreed boundaries.

🟢 Share conventions, not one giant messy playbook: Agree on common folder structure, naming, inventory layout, vault/secret handling, and testing habits (--syntax-check, --check, --diff), while keeping team-specific variables and playbooks modular.

🟡 Measure whether it actually helps: After each department runs its trial, compare manual effort, error rates, and handoff speed—if Ansible makes daily work clearer and safer, expand it; if a task is too rare or risky to automate cleanly, keep it documented and manual.



Having a dedicated Ansible control node in Purdue Zone 3.5 for the network team and another control node in Zone 2.5 (iDMZ) for the support team makes a lot of sense in a segmented IT/OT environment.

### 2.2 Unified Infrastructure Automation

By having every department manage their infrastructure through code within a shared repository, we are adopting a GitOps workflow. This means we achieve Unified Infrastructure Automation, where changes from the Network, Security, and Support teams are safely coordinated, documented, and deployed in a single, reliable steps.

![now](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/now.png)


🚀 Domain Expertise: 

Each specialized team focuses on the technical areas they master best whether:

* Configuring network switches and firewalls
* Managing Linux server deployments and patching
* Orchestrating virtual machines

🌀 Unified Orchestration: 

Ansible acts as the central hub that bridges these distinct technical silos, allowing disparate infrastructure layers to be managed through a single automated workflow.

🚤 End-to-End Delivery: 

By combining their specialized knowledge and working in close harmony, the teams ensure that the entire technology stack functions reliably, securely, and efficiently as a cohesive end product.

![ansible_circle2](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/ansible_circle2.png)


### Ansible and Red Hat models 🎩

Ansible is owned by Red Hat, a subsidiary of IBM.

You can go all the way to full-scale enterprise production with the open-source version of Ansible. There are no artificial limits on the number of servers, features, or automation tasks you can run for free.


### What You Can Do for Free 🆓

* Unlimited Scale: You can automate 5 servers or 50,000 servers without paying a dime.
* Full Automation Power: Every core capability—like configuring servers, deploying apps, managing cloud infrastructure (AWS, Azure, Google Cloud), and configuring network hardware—works out of the box.
* Access Community Modules: You get free access to thousands of pre-built automation scripts (called Collections) created by the community and major tech vendors on Ansible Galaxy.
* Add a Free Web UI: If you outgrow the command line, you can install AWX (the free, open-source version of Red Hat's visual dashboard) or Semaphore UI (a lightweight, popular open-source web interface for Ansible).
* Integrate with CI/CD: You can easily plug free Ansible into other free tools like GitLab CI, GitHub Actions, or Jenkins to schedule jobs, store passwords securely, and track who ran what.



### Where You Hit a Wall (The Trade-offs) 💸

While there are no technical walls, you will eventually face operational trade-offs as your team grows:

* Maintenance Burden: Running free tools like AWX requires a dedicated Kubernetes cluster and regular manual upgrades, which takes time and expertise to maintain.
* No Safety Net: If a critical production automation breaks at 2:00 AM, you have to fix it yourself using documentation and community forums rather than calling Red Hat support.
* Compliance & Auditing: Strict industries (like banking or healthcare) often require legally certified software and guaranteed vendor accountability, which only comes with a paid subscription.



### The Bottom Line

If you have a skilled technical team willing to manage your own setup, you never have to pay for Ansible. Companies usually only pay when they want to save engineering time on maintenance, pass compliance audits easily, or get 24/7 vendor support.


---

# 2. Ansible Technical Information and Resources for learning

### Ansible on Azure Microsoft (the POC lab)

Red Hat Ansible integrates with Microsoft technologies to automate cloud infrastructure, Windows Server environments, and Active Directory (AD).

https://learn.microsoft.com/en-us/azure/developer/ansible/


![ms](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/ms.png)




### Ansible explained in 60 seconds youtube and other videos

Ansible explained in 60 seconds

* https://www.youtube.com/shorts/qygKrliJbRg


Ansible in 100 Seconds

* https://www.youtube.com/watch?v=xRMPKQweySE

Ansible and Terraform in 60 seconds youtube

* https://www.youtube.com/shorts/q2ZfgKPvp2E


Terraform in 100 Seconds

* https://www.youtube.com/watch?v=tomUWcQ0P3k

You need to learn Ansible right now - 20 min

* https://www.youtube.com/watch?v=5hycyr-8EKs

---

![ansible3](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/ansible3.png)


As shown in the preceding figure, most Ansible environments have three main components:

* Control node
  A system on which Ansible is installed. You run Ansible commands such as ansible or ansible-inventory on a control node.

* Inventory
  A list of managed nodes that are logically organized. You create an inventory on the control node to describe host deployments to Ansible.


```ini
# Version: 2.0.0
# Description: Multi-zone Ansible static inventory defining topological zones, functional roles, and connection parameters.

[control_node]
ansiblectr01 ansible_host=10.68.68.4 ansible_user=azureuser ansible_connection=local

[idmz_nodes]
zabbix01 ansible_host=10.68.68.5 ansible_user=azureuser
mysql01 ansible_host=10.68.68.6 ansible_user=azureuser

[ot_nodes]
zabbix02 ansible_host=10.68.20.4 ansible_user=azureuser
```

* Managed node
  A remote system, or host, that Ansible controls, all the host in the inventory.


Now you can make playbook and run it on all hosts.


Playbook

```yml
---
# Version: 1.0.1
# Author: aspen
# Description: Ping validation playbook with privilege escalation explicitly disabled

- name: Verify Connectivity Across Purdue Lab Nodes
  hosts: ot_nodes:idmz_nodes
  gather_facts: false
  become: false
  tasks:
    - name: Ping all inventory hosts
      ansible.builtin.ping:
```

Docs




* https://docs.ansible.com/projects/ansible/latest/getting_started/index.html

## Learn Ansible?

Getting started with Ansible

* https://docs.ansible.com/projects/ansible/latest/getting_started/index.html

Ready to start using Ansible? Get up and running in a few easy steps.

* https://docs.ansible.com/projects/ansible/latest/getting_started/introduction.html



### Ansible.Builtin

* https://docs.ansible.com/projects/ansible/latest/collections/ansible/builtin/index.html

### Ansible Collection Index

* https://docs.ansible.com/projects/ansible/latest/collections/index.html

### Semaphore UI for Ansible

Short video

* https://www.youtube.com/watch?v=LVKwud2Wno4


Docs Getting started with Ansible

* https://semaphoreui.com/

![ui](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/ui.png)



### Official Ansible Documentation Portal

The primary hub for getting started, understanding core concepts (inventories, playbooks, modules), and managing managed nodes.

https://docs.ansible.com/


### Ansible provides open-source automation that reduces complexity and runs everywhere.

https://docs.ansible.com/projects/ansible/latest/getting_started/introduction.html

### Introduction to Ansible Guide: Ansible Introduction & Use Cases

Covers the foundational design principles (agentless architecture, idempotency, and supported workflows).

https://docs.ansible.com/projects/ansible/latest/getting_started/introduction.html


### Red Hat Ansible Automation Platform Overview:


Details enterprise-grade execution, multi-vendor network automation, cloud provisioning, and orchestration features.

https://www.redhat.com/en/technologies/management/ansible

## Modules and scenarios

### This module is able to Download and install Windows update

This module is part of the ansible.windows collection (version 3.9.2).

ansible.windows.win_updates:

* https://docs.ansible.com/projects/ansible/latest/collections/ansible/windows/win_updates_module.html

### This module is able to configure a FortiGate or FortiOS (FOS) device

This module is able to configure a FortiGate or FortiOS (FOS) device by allowing the user to set and modify system feature and interface category. Examples include all parameters and values need to be adjusted to datasources before usage. Tested with FOS v6.0.0

https://docs.ansible.com/projects/ansible/latest/collections/fortinet/fortios/fortios_system_interface_module.html

### Infrastructure-as-Code (IaC): Benefits And Best Practices Fortinet

https://www.fortinet.com/resources/cyberglossary/infrastructure-as-code


### How to automate devices using the Ansible CIP collection Rockwell Automation and Red Hat

https://developers.redhat.com/articles/2023/01/10/automate-devices-using-ansible-cip

### Collection to manage Programmable Logic Controllers (PLC) via the Common Industrial Protocol (CIP).

https://github.com/ansible-collections/community.cip

### Siemens automates communication security with Red Hat Ansible

https://www.redhat.com/en/resources/siemens-case-study


### Equinor Building and deploying with speed

"While everyone does a little bit of everything in the team, they also have certain areas they’re more focused on. Petter’s working on what they call the “lower layer”; where they develop the cluster that Fibra runs on. This means he’s working heavily with Kubernetes, Docker, Helm charts, server operations and Ansible."

https://www.equinor.com/magazine/fibra-frontier

### BP modernizes infrastructure, introduces DevOps with self-service platform

https://www.redhat.com/en/success-stories/bp

### Ansible Network Examples

This document describes some examples of using Ansible to manage your network infrastructure.

https://docs.ansible.com/projects/ansible/latest/network/user_guide/network_best_practices_2.5.html

### Ansible can configure and manage network switches from a wide variety of hardware vendors using specialized


Major Supported Switch Platforms

| Vendor / Platform Family | Operating System & Edition               | Ansible Collection / Module Namespace |
| :----------------------- | :--------------------------------------- | :------------------------------------ |
| **Cisco**                | Cisco IOS / IOS-XE                       | `cisco.ios`                           |
| **Cisco**                | Cisco NX-OS (Nexus)                      | `cisco.nxos`                          |
| **Cisco**                | Cisco IOS-XR                             | `cisco.iosxr`                         |
| **Cisco**                | Cisco Meraki                             | `cisco.meraki`                        |
| **Arista**               | Arista EOS                               | `arista.eos`                          |
| **Juniper**              | Juniper Junos OS                         | `junipernetworks.junos`               |
| **Dell**                 | Dell OS6, OS9, OS10 (PowerSwitch)        | `dell.os6`, `dell.os9`, `dell.os10`   |
| **Aruba / HP**           | Aruba, ProCurve, Comware                 | Community and vendor modules          |
| **Other Vendors**        | VyOS                                     | `vyos.vyos`                           |
| **Other Vendors**        | Nokia SR OS                              | `nokia.sros`                          |
| **Other Vendors**        | Extreme Networks, Huawei, MikroTik, etc. | EXOS, VOSS, CloudEngine, RouterOS     |


https://docs.ansible.com/projects/ansible/latest/collections/index.html


### Ansible can configure, provision, and manage several major hypervisors and virtualization platforms

Ansible can configure, provision, and manage several major hypervisors and virtualization platforms using official or community-supported Ansible collections.


Supported and Configurable Hypervisors

| Hypervisor / Cloud Platform                          | Ansible Collection                                                                         | Core Capabilities & Management Features                                                                                             |
| :--------------------------------------------------- | :----------------------------------------------------------------------------------------- | :---------------------------------------------------------------------------------------------------------------------------------- |
| **VMware (vSphere / ESXi / vCenter)**                | `community.vmware` (or certified `vmware.vmware` / `vmware.ansible_vcenter_plugin` suites) | Provision, clone, power on/off, reconfigure VMs, manage datastores, networks, and dynamic inventories                               |
| **Proxmox VE (Virtual Environment)**                 | `community.proxmox`                                                                        | Create, start, stop, delete, and configure KVM virtual machines and LXC containers                                                  |
| **Microsoft Hyper-V & SCVMM**                        | `microsoft.hyperv` and `microsoft.scvmm`                                                   | Provision VMs, manage virtual processors, memory, network adapters, and Windows-specific guest configurations via PowerShell Direct |
| **KVM / Libvirt (Linux Kernel-based VM)**            | `community.libvirt` (e.g., `community.libvirt.virt_install`)                               | Declare and provision virtual machines via libvirt and qemu                                                                         |
| **Amazon EC2 / Cloud Hypervisors (AWS, Azure, GCP)** | `amazon.aws`, `azure.azcollection`, `google.cloud`                                         | Manage cloud-native instances running on underlying hypervisor fleets                                                               |

You can browse and install these modules via the Ansible Community Documentation Index or Ansible Galaxy.

Ansible Community Documentation

https://docs.ansible.com/projects/ansible/latest/collections/index.html

Ansible Galaxy

https://galaxy.ansible.com/ui/


### Octopus Deploy vs. Ansible at a Glance

| Area                     | Octopus Deploy                                                                                   | Ansible                                                                              |
| :----------------------- | :----------------------------------------------------------------------------------------------- | :----------------------------------------------------------------------------------- |
| **Best Strength**        | Release pipelines, operational Runbooks, Windows/Linux app & maintenance tasks with UI/approvals | Agentless multi-domain automation across VMs, OSes, hypervisors, and network devices |
| **Ubuntu & Windows VMs** | Strong via Tentacle / SSH + PowerShell, Bash, or Python                                          | Strong via SSH + Python (Linux) and WinRM/PSRP (Windows)                             |
| **Proxmox / VMware VMs** | Possible via Runbook scripts/APIs, less native                                                   | Strong via dedicated hypervisor modules/collections                                  |
| **Switches & Routers**   | Script/API-driven via Workers (no agent on gear)                                                 | Strong via dedicated network modules/collections                                     |
| **Backup Jobs**          | Built-in Runbooks, schedules, and task logs                                                      | Strong via scheduled playbooks, roles, and scripts                                   |


If your main goal is VM creation on Proxmox/VMware + network switch/router config + mixed OS management, Ansible fits that end-to-end infrastructure scope more naturally, while Octopus Deploy shines when you want a strong UI, approval gates, and operational Runbooks for application rollouts and maintenance tasks.

Ansible and Octopus Deploy can definitely live together in the same environment—and in fact, pairing them often plays to each tool's strengths.


Let Ansible prepare the baseline, and Octopus deploy on top: For example, Ansible spins up the VM, configures the network/storage/base OS, and installs prerequisites, while Octopus deploys the application package or runs operational runbooks against that target.


Yes—you can use Ansible alone for the entire scenario: provisioning VMs on Proxmox or VMware, configuring switches and routers, managing and updating Ubuntu and Windows VMs, and handling backup jobs or maintenance tasks.

You only need another tool if you specifically want dedicated release/deployment pipelines, UI approval gates, or a separate operational runbook portal—otherwise, Ansible alone is more than enough to cover this whole environment.

# 3. Start IT/OT Lab (or demo)

Now it gets a bit technical, so ready for the ride or just want to see the live demo or video?

Live demo or private video, it does the same.

Let's see it in action private video on youtube.

* https://studio.youtube.com/video/jKFYvw-dxDk/edit

I belive you can follow this setup from A to B, but some details may have been changed in configuration files, but not in the readme file.

But I suggest you go to ansible.docs and learn the basics there.

What do you need besides your laptop?

* Azure subscription
* Azure knowledge advanced i.e Azure Administrator Associate: 
* * This teaches you advanced Azure: 
* * It tests your ability to implement, manage, and monitor Microsoft Azure environments across identity, governance, storage, compute, networking, and monitoring
* * [AZ-104 Azure Administrator Associate ](https://learn.microsoft.com/en-us/credentials/certifications/azure-administrator/?practice-assessment-type=certification)
* Github account
* Github knowledge basic



## Semaphore UI for Ansible after ansible cli demo

Short video

* https://www.youtube.com/watch?v=LVKwud2Wno4

Semaphore UI in your own environment. Start free, choose Pro for team automation and support, or Enterprise for business-critical operations.
 
* https://semaphoreui.com/pricing


Docs Getting started with Ansible

* https://semaphoreui.com/

![ui](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/ui.png)


## Firewall and practical information

## Whitelisted repo for ansiblectr01

| Rule ID    | Source Host    | Source Zone     | Destination FQDN / Host                          | Destination Zone    | Protocol / Port | Purpose                                                            |
| :--------- | :------------- | :-------------- | :----------------------------------------------- | :------------------ | :-------------- | :----------------------------------------------------------------- |
| **FW-01a** | `ansiblectr01` | Zone 2.5 (iDMZ) | `archive.ubuntu.com`, `security.ubuntu.com`      | External / Internet | TCP 80, 443     | Ubuntu base OS packages, security patches, and system dependencies |
| **FW-01b** | `ansiblectr01` | Zone 2.5 (iDMZ) | `ppa.launchpadcontent.net`, `galaxy.ansible.com` | External / Internet | TCP 80, 443     | Ansible PPA repository and Ansible Galaxy collection access        |
| **FW-01c** | `ansiblectr01` | Zone 2.5 (iDMZ) | `repo.zabbix.com`                                | External / Internet | TCP 80, 443     | Zabbix official repository and package updates                     |

## Firewall Rule Matrix (Purdue / ISA-95 Architecture)

| Rule ID    | Source Host           | Source Zone         | Destination FQDN / Host                          | Destination Zone    | Protocol / Port      | Purpose                                             |
| :--------- | :-------------------- | :------------------ | :----------------------------------------------- | :------------------ | :------------------- | :-------------------------------------------------- |
| **FW-01a** | `ansiblectr01`        | Zone 2.5 (iDMZ)     | `archive.ubuntu.com`, `security.ubuntu.com`      | External / Internet | TCP 80, 443          | Ubuntu OS repository update traffic                 |
| **FW-01b** | `ansiblectr01`        | Zone 2.5 (iDMZ)     | `repo.zabbix.com`, `cdn.zabbix.com`              | External / Internet | TCP 80, 443          | Zabbix APT repository & Agent2 `.msi` downloads     |
| **FW-01c** | `ansiblectr01`        | Zone 2.5 (iDMZ)     | `ppa.launchpadcontent.net`, `galaxy.ansible.com` | External / Internet | TCP 80, 443          | Ansible PPA repository & Ansible Galaxy collections |
| **FW-02**  | `ansiblectr01`        | Zone 2.5 (iDMZ)     | `zabbix01`, `mysql01`                            | Zone 2.5 (iDMZ)     | TCP 22               | Ansible SSH configuration & management              |
| **FW-03**  | `ansiblectr01`        | Zone 2.5 (iDMZ)     | `zabbix02`                                       | Zone 2 (Control/OT) | TCP 22               | Ansible SSH configuration & management              |
| **FW-04**  | `ansiblectr01`        | Zone 2.5 (iDMZ)     | Windows VMs                                      | Zone 2 (Control/OT) | TCP 5985, 5986 or 22 | Ansible WinRM / SSH management                      |
| **FW-05**  | `zabbix01`, `mysql01` | Zone 2.5 (iDMZ)     | `ansiblectr01`                                   | Zone 2.5 (iDMZ)     | TCP 3142             | Internal APT package updates (`apt-cacher-ng`)      |
| **FW-06**  | `zabbix02`            | Zone 2 (Control/OT) | `ansiblectr01`                                   | Zone 2.5 (iDMZ)     | TCP 3142             | Internal APT package updates (`apt-cacher-ng`)      |
| **FW-07**  | Windows VMs           | Zone 2 (Control/OT) | `ansiblectr01`                                   | Zone 2.5 (iDMZ)     | TCP 80               | Apache HTTP download of `zabbix_agent2.msi`         |
| **FW-08**  | `zabbix01`            | Zone 2.5 (iDMZ)     | `mysql01`                                        | Zone 2.5 (iDMZ)     | TCP 3306             | MySQL database query traffic                        |
| **FW-09**  | `zabbix02`            | Zone 2 (Control/OT) | `zabbix01`                                       | Zone 2.5 (iDMZ)     | TCP 10051            | Active Proxy metric data push                       |
| **FW-10**  | Windows VMs           | Zone 2 (Control/OT) | `zabbix02`                                       | Zone 2 (Control/OT) | TCP 10051            | Zabbix Agent2 active metric submission              |
| **FW-11**  | Admin Workstations    | Level 3.5 (IT)      | `zabbix01`                                       | Zone 2.5 (iDMZ)     | TCP 80, 443          | Zabbix Web Frontend user interface access           |

Read more if needed:

We thought about

* IEC 62443-3-3 / ISA-95
* NIST SP 800-82 Rev. 3 (Guide to OT Security)
* CIS Controls v8

* https://github.com/spawnmarvel/kvm-lab/blob/main/research_1_IT-OT_zabbix_stack/firewall_rule_matrix.md


## Vnet and subnet

Zone 1: External access public ip

Subnet 1 (iDMZ / Management) zone 2.5:

Address range: 10.68.68.0/24

Covers: 10.68.68.4 (ansiblectr01), 10.68.68.5 (zabbix01), and ip tbd (mysql01).

Subnet 2 (OT / Target) zone 2.0:

Address range: 10.68.20.0/24

Covers: ip tbd (zabbix02)


![vnet](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/vnet.png)

## VM's Azure Retirement of default outbound access: scope and impact

That is correct. Microsoft has shifted default outbound access to restricted/disabled for new virtual machines in Azure.

When a VM does not have explicit outbound connectivity configured—such as through an Azure NAT Gateway, a load balancer with outbound rules, or an explicit public IP with outbound rules configured under the newer security models—it cannot initiate outbound connections to the public internet.

Opening port 8080, 80, and 443 with source "Any" and destination "Any" via a Network Security Group (NSG) rule would bypass your internal caching architecture and expose your nodes directly to the public internet.

Only your controller node (ansiblectr01 at 10.68.68.4) needs direct internet access to pull fresh packages from the public repositories and cache them via apt-cacher-ng.

Adding a public IP address to zabbix01 allows you to access the Zabbix web interface from your browser while keeping outbound internet access blocked via your Network Security Group (NSG) rules.

Yes, exactly. Under Azure's default outbound access policy, assigning a public IP address to a virtual machine (such as zabbix01) does not automatically grant it outbound internet access.

https://learn.microsoft.com/en-us/azure/virtual-network/ip-services/default-outbound-access?tabs=portal

## Virtual machines in Rg-swc-ansiblestack-01

* ansiblectr01, 10.68.68.4, with public ip and allow internet
* azureuser/ ouch no-> imsdal, you know


## Virtual machines in Rg-swc-vms-01

* zabbix01, 10.68.68.5, (with public ip also, but no outbund internet, deny with NSG) later
* mysql01, 10.68.68.52, no outbund internet by default
* zabbix02, 10.68.20.15, no outbund internet by default


# Ansible configuration POC

## Create ansiblectr01 Subnet 1 (iDMZ / Management)

![ansible](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/ansiblectr01.png)

## Install Ansible on ansiblectr01


ansiblectr01 | Network settings Outbund port rule added

Allow_internet

![nsg inet](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/nsg_inet.png)

10.68.68.4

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

# check collections
ansible-galaxy collection list
```
Log

```console
ansible [core 2.21.5]
  config file = /etc/ansible/ansible.cfg
  configured module search path = ['/home/azureuser/.ansible/plugins/modules', '/usr/share/ansible/plugins/modules']
  ansible python module location = /usr/lib/python3/dist-packages/ansible
  ansible collection location = /home/azureuser/.ansible/collections:/usr/share/ansible/collections
  executable location = /usr/bin/ansible
  python version = 3.14.4 (main, Aug 20 2026, 10:41:58) [GCC 15.2.0] (/usr/bin/python3)
  jinja version = 3.1.6
  pyyaml version = 6.0.3 (with libyaml v0.2.5)
```

https://docs.ansible.com/projects/ansible/latest/installation_guide/installation_distros.html

### Create folder structure

```bash
mkdir io_ot_lab
cd io_ot_lab
mkdir inventory
cd inventory
touch hosts.ini
cd..
mkdir playbooks
touch ansible.cfg

ls
ansible.cfg  inventory  playbooks
```


## Create zabbix01 Subnet 1 (iDMZ / Management)

10.68.68.5

```bash
# ssh into vm
Last login: Wed Nov 11 18:25:27 2026 from 10.68.68.4
azureuser@zabbix01
```

![zabbix01](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/zabbix01.png)

## Populate folder structure and verify ssh

```bash

azureuser@ansiblectr01

cd io_ot_lab/

sudo nano inventory/hosts.ini
```

Configure inventory/hosts.ini

```ini
[ot_nodes]
zabbix01 ansible_host=10.68.68.5 ansible_user=azureuser

[ot_nodes:vars]
ansible_connection=ssh
```

```bash
ansible-inventory -i inventory/hosts.ini --list
```
Verification: Run ansible-inventory -i inventory/hosts.ini --list to ensure Ansible parses the host definition correctly.

```console
azureuser@ansiblectr01:~/io_ot_lab$ ansible-inventory -i inventory/hosts.ini --list
{
    "_meta": {
        "hostvars": {
            "10.68.68.5": {
                "ansible_connection": "ssh",
                "ansible_user": "azureuser"
            }
        },
        "profile": "inventory_legacy"
    },
    "all": {
        "children": [
            "ungrouped",
            "ot_nodes"
        ]
    },
    "ot_nodes": {
        "hosts": [
            "10.68.68.5"
        ]
    }
}
```
Update your root ansible.cfg file to set the default inventory path and disable strict host key checking for lab environments:

```bash
azureuser@ansiblectr01

cd io_ot_lab/

sudo nano ansible.cfg
```

```ini
[defaults]
callbacks_enabled = profile_tasks, timer
inventory = inventory/hosts.ini
host_key_checking = False
retry_files_enabled = False
interpreter_python = auto_silent
```

```bash

#  Verification: Run ansible-config view to confirm the active configuration.
ansible-config

# o view your active ansible.cfg configuration file cleanly, use the view action argument:
ansible-config view

```

### Enable passwordless, secure SSH authentication and log on ansiblectr01 in /opt/ansible

To enable passwordless, secure SSH authentication from your Ansible controller node (ansiblectr01, 10.68.68.4) to your target host (10.68.68.5), you need to generate an SSH key pair on the controller and copy the public key to the remote host.


> [!NOTE]  
> Highlights information that users should take into account, even when skimming.


```bash

azureuser@ansiblectr01

ssh-keygen -t rsa -b 4096 -N "" -f ~/.ssh/id_rsa

ls -la ~/.ssh/id_rsa.pub

# Copy Public Key to Target Node
ssh-copy-id -i ~/.ssh/id_rsa.pub azureuser@10.68.68.5

# ssh login with key no pass
ssh azureuser@10.68.68.5

# permission annd access to /opt/ansible
sudo mkdir -p /opt/ansible
sudo chown -R azureuser:azureuser /opt/ansible
```

Lets update the ansible.cfg and add a log path also

```ini
# Version: 1.1.0
# Description: Global Ansible configuration with password-prompted privilege escalation for lab automation.

[defaults]
inventory = ./inventory/hosts.ini
remote_user = azureuser
private_key_file = ~/.ssh/id_rsa
host_key_checking = False
retry_files_enabled = False
stdout_callback = default
log_path = /opt/ansible/automation.log

[privilege_escalation]
become = True
become_method = sudo
become_user = root
become_ask_pass = False
```

## Playbook linux ping_hosts.yml


```bash
azureuser@ansiblectr01

cd io_ot_lab/

sudo nano playbooks/ping_hosts.yml

```

ping_hosts.yml

```yml
---
# Version: 1.0.1
# Description: Ping validation playbook with privilege escalation explicitly disabled

- name: Verify Connectivity Across Purdue Lab Nodes
  hosts: ot_nodes
  gather_facts: false
  become: false
  tasks:
    - name: Ping all inventory hosts
      ansible.builtin.ping:
```


Run it

```bash
ansible-playbook -i inventory/hosts.ini playbooks/ping_hosts.yml
```
log

```console
PLAY [Verify Connectivity Across Purdue Lab Nodes] ******************************************

TASK [Ping all inventory hosts] *************************************************************
[...]
ok: [10.68.68.5]

PLAY RECAP **********************************************************************************
10.68.68.5                 : ok=1    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0


```

## Set up apt-cacher-ng and Apache on ansiblectr01


```bash
sudo apt update
sudo apt install -y apt-cacher-ng apache2


```
Allow HTTP tunnels through Apt-Cacher NG? Yes



### Allowed remote repositories

```bash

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

What your acng.conf changes on ansiblectr01 do for you:

* Remap-zabbix: repo.zabbix.com ; [repo.zabbix.com/](https://repo.zabbix.com/) lets APT cache and serve packages from repo.zabbix.com through apt-cacher-ng once the Zabbix repository is added to APT sources.

* PassThroughPattern: .* allows HTTPS/CONNECT traffic to pass through apt-cacher-ng for APT repositories that use HTTPS.

#### Scenario

Download the .deb on ansiblectr01 (or delegate_to: ansiblectr01) and copy it to /tmp/ on zabbix01 with ansible.builtin.copy

Once zabbix-release_latest_7.0+ubuntu26.04_all.deb is staged onto /tmp/ on zabbix01 and installed with ansible.builtin.apt (deb: ...), APT will read the new Zabbix repository configuration and route future apt update and apt upgrade / package installs for Zabbix through your /etc/apt/apt.conf.d/01proxy setting and apt-cacher-ng on ansiblectr01 (10.68.68.4:3142).


## Playbook linux configure_apt_proxy.yml


```bash
azureuser@ansiblectr01

cd io_ot_lab

sudo nano playbooks/cofigure_apt_proxy.yml


```
configure_apt_proxy.yml

```yml
---
# Version: 1.0.3
# Description: Configures APT HTTP and HTTPS proxy settings for internal caching across nodes.

- name: Configure Internal APT Caching Proxy
  hosts: ot_nodes
  become: true
  tasks:
    - name: Set APT Proxy configuration file
      ansible.builtin.copy:
        dest: /etc/apt/apt.conf.d/01proxy
        content: |
          Acquire::http::Proxy "http://10.68.68.4:3142/ubuntu/";
          Acquire::https::Proxy "http://10.68.68.4:3142/ubuntu/";
        owner: root
        group: root
        mode: '0644'

```

Run it

```bash
azureuser@ansiblectr01

cd io_ot_lab

ansible-playbook -i inventory/hosts.ini playbooks/configure_apt_proxy.yml --check


```

Log

```console
PLAY [Configure Internal APT Caching Proxy] *************************************************

TASK [Gathering Facts] *********************************************************************
[...]

ok: [10.68.68.5]

TASK [Set APT Proxy configuration file] *****************************************************
changed: [10.68.68.5]

PLAY RECAP **********************************************************************************
10.68.68.5                 : ok=2    changed=1    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

The dry-run check mode completed successfully (changed=1, failed=0), confirming that Ansible can connect to your managed node and properly deploy the APT proxy configuration file.


Run it and apply it

```bash
azureuser@ansiblectr01

cd io_ot_lab

# ansible-playbook -i inventory/hosts.ini playbooks/configure_apt_proxy.yml --limit ot_nodes
# or
ansible-playbook -i inventory/hosts.ini playbooks/configure_apt_proxy.yml --limit zabbix01

```

log

```console
PLAY [Configure Internal APT Caching Proxy] *************************************************

TASK [Gathering Facts] **********************************************************************

[...]
TASK [Set APT Proxy configuration file] *****************************************************
changed: [zabbix01]

PLAY RECAP **********************************************************************************
zabbix01                   : ok=2    changed=1    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```
### Veriy manual update on zabbix01


```bash
ssh azureuser@10.68.68.5

sudo apt update

sudo apt upgrade

```

![zabbix01 update](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/zabbix01_update.png)

Stop the apt cacher ng and verify no updates possible on zabbix01

```bash
azureuser@ansiblectr01

sudo systemctl stop apt-cacher-ng

ssh azureuser@10.68.68.5
```

No updates

The Connection refused error on port 3142 confirms that zabbix01 is actively trying to route its package updates through your controller's proxy, but the proxy service is currently stopped or unreachable.

Yes, exactly. The connection refusal error when the proxy service was stopped—followed by the successful package fetch once started—proves that zabbix01 relies entirely on your internal proxy (ansiblectr01 at 10.68.68.4:3142) for package updates.

![zabbix01 update fail](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/zabbix01_update_fail.png)


## Playbook linux update_apt.yml with callbacks_enabled = profile_tasks, timer

```bash
azureuser@ansiblectr01:~/io_ot_lab
sudo nano playbooks/update_apt.yml

```

update_apt.yml

```yml
---
# Version: 1.0.0
# Description: Updates package cache and safely upgrades system packages across managed nodes using the APT proxy.

- name: Update and Upgrade System Packages
  hosts: ot_nodes
  become: true
  tasks:
    - name: Update apt repository cache
      ansible.builtin.apt:
        update_cache: true
        cache_valid_time: 3600

    - name: Perform a safe upgrade of installed packages
      ansible.builtin.apt:
        upgrade: safe
```
run it

```bash
ansiblectr01

cd io_ot_lab/

ansible-playbook -i inventory/hosts.ini playbooks/update_apt.yml --limit zabbix01 --check

# if the play is ok, remove --check with --diff and or --limit
ansible-playbook -i inventory/hosts.ini playbooks/update_apt.yml --limit zabbix01

```

log

```console
PLAY [Update and Upgrade System Packages] ***************************************************

TASK [Gathering Facts] **********************************************************************
Wednesday 11 November 2026  20:04:56 +0000 (0:00:00.014)       0:00:00.014 ****
ok: [zabbix01]

TASK [Update apt repository cache] **********************************************************
Wednesday 11 November 2026  20:04:58 +0000 (0:00:01.995)       0:00:02.010 ****
ok: [zabbix01]

TASK [Perform a safe upgrade of installed packages] *****************************************
Wednesday 11 November 2026  20:04:59 +0000 (0:00:00.897)       0:00:02.907 ****
ok: [zabbix01]

PLAY RECAP **********************************************************************************
zabbix01                   : ok=3    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0


TASKS RECAP *********************************************************************************
Wednesday 11 November 2026  20:05:00 +0000 (0:00:01.239)       0:00:04.147 ****
===============================================================================
Gathering Facts ---------------------------------------------------------------------- 2.00s
Perform a safe upgrade of installed packages ----------------------------------------- 1.24s
Update apt repository cache ---------------------------------------------------------- 0.90s

PLAYBOOK RECAP ******************************************************************************
Playbook run took 0 days, 0 hours, 0 minutes, 4 seconds
```

Now we have more output for time and date and more.


![playbook progress](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/playbook_progress.png)


## Current vms

![vms0](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/vms0.png)


# Semaphore UI POC

## Install Semaphore UI on ansiblectr01 with SQLite

### We could do it with Ansible playbook also/ this is manual install to get to know it

> [!NOTE]  
> Highlights information that users should take into account, even when skimming.

To install Ansible Semaphore (a modern UI for Ansible) on your ansiblectr01 node, you can run Semaphore as a systemd service backed by a database (such as SQLite, which is lightweight and ideal for standalone controller nodes).

```bash
ansiblectr01

wget https://github.com/semaphoreui/semaphore/releases/download/v2.17.15/semaphore_2.17.15_linux_amd64.deb

ls -la semaphore_2.17.15_linux_amd64.deb
-rw-rw-r-- 1 azureuser azureuser 18833690 Feb 27  2026 semaphore_2.17.15_linux_amd64.deb

# Install the downloaded Debian package using dpkg:
sudo dpkg -i semaphore_2.17.15_linux_amd64.deb

# 
semaphore setup

```
1. Follow the interactive prompts to define your database settings, administrator account, and HTTP port.
Verification: Check that your configuration file (or database) has been created successfully in the directory specified during setup.

```txt

Sqlite

Configuration path: Press Enter to accept the default or specify /etc/semaphore/config.json.

Database dialect: Choose sqlite3.

Path to SQLite database: Specify /home/azureuser/io_ot_lab/semaphore.db

Path to Playbooks: Point this directly to your lab directory (/home/azureuser/io_ot_lab/playbooks).

Admin account details: Enter your desired username, email, and password for accessing the web UI.
```

2. Configure SQLite and Paths

Review your generated configuration file (for example, in your project folder or /etc/semaphore/config.json) to confirm that the SQLite database path and your Ansible playbook directories are correctly mapped:


```bash
ansiblectr01

ls
ansible.cfg  config.json  inventory  playbooks  semaphore.db

# check you config
cat config.json
```
Your config.json is missing the playbook_path and port keys required for Semaphore to locate your playbooks and serve the web interface. Update your config.json file to include them.

```bash
sudo nano config.json

```
Added

```json
"playbook_path": "/home/azureuser/io_ot_lab/playbooks",
        "port": "3000",
```
Rerun validation

```bash
semaphore setup --config /home/azureuser/io_ot_lab/config.json

# check all steps


```

Create service file

```bash
# Create the Systemd Service File
sudo nano /etc/systemd/system/semaphore.service
```

file

```ini
[Unit]
Description=Semaphore UI Ansible Automation Server
After=network.target

[Service]
User=azureuser
WorkingDirectory=/home/azureuser/io_ot_lab
ExecStart=/usr/bin/semaphore server --config /home/azureuser/io_ot_lab/config.json
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
```
Reload it

```bash
# Reload systemd to recognize or update the service configuration, then start and enable Semaphore:
sudo systemctl daemon-reload
sudo systemctl enable --now semaphore.service

sudo systemctl status semaphore.service
● semaphore.service - Semaphore UI Ansible Automation Server
     Loaded: loaded (/etc/systemd/system/semaphore.service; enabled; preset: enabled)
     Active: active (running) since Wed 2026-11-11 20:27:17 UTC; 9s ago
```

### Accessing Semaphore UI


Add allow in semaphore 3000 tcp, NSG.


https://semaphoreui.com/docs/admin-guide/installation/package-manager


https://semaphoreui.com/


URL: [http://10.68.68.4:3000](http://10.68.68.4:3000) (or via your controller's accessible IP/port)


![sema](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/sema.png)

### SSL/TLS Certificates


```bash
sudo openssl req -x509 -nodes -days 3650 -newkey rsa:2048 \
  -keyout /home/azureuser/io_ot_lab/semaphore.key \
  -out /home/azureuser/io_ot_lab/semaphore.crt \
  -subj "/CN=10.68.68.4"

sudo chown azureuser:azureuser /home/azureuser/io_ot_lab/semaphore.key /home/azureuser/io_ot_lab/semaphore.crt
chmod 600 /home/azureuser/io_ot_lab/semaphore.key

sudo nano config.json
```

Update your /home/azureuser/io_ot_lab/config.json to include the certificate and key paths:

```json
"tls_cert": "/home/azureuser/io_ot_lab/semaphore.crt",
        "tls_key": "/home/azureuser/io_ot_lab/semaphore.key",
```

```bash
sudo systemctl restart semaphore.service
sudo systemctl status semaphore.service
```


Enable service

```bash
sudo nano /etc/systemd/system/semaphore.service
```

```ini

[Unit]
[Unit]
Description=Semaphore UI Ansible Automation Server
After=network.target

[Service]
User=azureuser
WorkingDirectory=/home/azureuser/io_ot_lab
ExecStart=/usr/bin/semaphore server --config /home/azureuser/io_ot_lab/config.json
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target

```

```bash
sudo systemctl daemon-reload
sudo systemctl restart semaphore.service

 sudo systemctl status semaphore.service
● semaphore.service - Semaphore UI Ansible Automation Server
     Loaded: loaded (/etc/systemd/system/semaphore.service; enabled; preset: enabled)
     Active: active (running) since Wed 2026-11-11 20:42:22 UTC; 1min 23s ago
```

###  Apache in front of Semaphore for secure HTTPS access


```bash
 sudo systemctl status apache2.service
● apache2.service - The Apache HTTP Server
     Loaded: loaded (/usr/lib/systemd/system/apache2.service; enabled; preset: enabled)
     Active: active (running) since Wed 2026-11-11 19:09:00 UTC; 1h 50min ago

# Enable Apache's proxy, proxy_http, ssl, and rewrite modules required for handling reverse proxying and SSL termination:
sudo a2enmod proxy proxy_http ssl rewrite headers

sudo nano /etc/apache2/sites-available/semaphore.conf
```

Use public ip not x.xxx.xx.x
```txt
<VirtualHost *:443>
    ServerName x.xx.xx.x

    SSLEngine on
    SSLCertificateFile /home/azureuser/io_ot_lab/semaphore.crt
    SSLCertificateKeyFile /home/azureuser/io_ot_lab/semaphore.key

    ProxyPreserveHost On
    ProxyRequests Off

    # Proxy traffic to Semaphore running on plain HTTP port 3000
    ProxyPass / http://127.0.0.1:3000/
    ProxyPassReverse / http://127.0.0.1:3000/

    # WebSocket support for live playbook logs
    RewriteEngine On
    RewriteCond %{HTTP:Upgrade} =websocket [NC]
    RewriteRule /(.*)  ws://127.0.0.1:3000/$1 [P,L]
    RewriteCond %{HTTP:Upgrade} !=websocket [NC]
    RewriteRule /(.*)  http://127.0.0.1:3000/$1 [P,L]

    ErrorLog ${APACHE_LOG_DIR}/semaphore_error.log
    CustomLog ${APACHE_LOG_DIR}/semaphore_access.log combined
</VirtualHost>
```
Enable the Apache Site and Restart Service

```bash
sudo a2ensite semaphore.conf
sudo a2dissite 000-default.conf
sudo apache2ctl configtest
sudo systemctl restart apache2

# Verification: The config test returns Syntax OK, and sudo systemctl status apache2 shows active (running).
sudo systemctl status apache2.service
● apache2.service - The Apache HTTP Server
     Loaded: loaded (/usr/lib/systemd/system/apache2.service; enabled; preset: enabled)
     Active: active (running) since Wed 2026-11-11 21:01:03 UTC; 24s ago
```

Check your Inbound port rules to ensure there is a rule allowing TCP traffic on Port 443 from any source (or your client IP) to any destination.
Verification: If port 443 is missing, click Add inbound port rule, set destination port ranges to 443, protocol to TCP, action to Allow, and save.


Validity
Not Before
Wed, 11 Nov 2026 20:33:20 GMT
Not After
Sat, 08 Nov 2036 20:33:20 GMT 


![ssl](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/ssl.png)

now that Apache is handling SSL termination on port 443 and securely proxying traffic to Semaphore locally, you should clean up and close port 3000 in your Azure Network Security Group (NSG) so external traffic is forced through the secure HTTPS proxy.

![nsg remove](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/nsg_remove.png)

https://www.sslshopper.com/ssl-checker.html

Yes we use a self signed cert.

![cert2](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/cert2.png)




## Setup Ansible ansiblectr01 with Semaphore

* Playbooks live locally: You write, edit, and store your .yml playbook files directly in your local directory on the controller node (/home/azureuser/io_ot_lab/playbooks/).
* Semaphore links to them: Semaphore reads those local files (or your connected Git repository) and provides the buttons, access keys, inventory mappings, and web triggers to execute them.

Next Steps in the Web Interface

Log into Semaphore, click New Project, enter IO-OT Lab as the project name, and click Create.
Verification: You are redirected to the new project dashboard view.

🔵 Add Repository: Point Semaphore to your local playbook directory or a Git repository if applicable.

🔵 Add Inventory: Define your inventory path (inventory/hosts.ini).

🔵 Add Environment / Access Keys: Configure your SSH private key so Semaphore can authenticate against your managed nodes (zabbix01, mysql01, zabbix02).

🔵 Create Templates: Link your playbooks (configure_apt_proxy.yml, update_apt.yml) to templates for easy execution directly from the dashboard

![setup sema2](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/setup_sema2.png)


## Playbooks linux Semaphore run

What to Do Next

To start running your automation tasks, you can proceed with creating your execution templates:

* Create Templates: Go to Templates in your Semaphore dashboard and link your playbooks (ping_hosts.yml, update_apt.yml, configure_apt_proxy.yml) to your Lab Inventory and Lab SSH Key.

* Run and Test: Trigger a run directly from the dashboard to verify that Semaphore successfully executes your playbooks against your lab nodes over SSH.


### linux ping_hosts.yml

![play ping](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/play_ping.png)

Run the playbook

![run sema ping](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/run_sema_ping.png)

Verify in Semaphore

![run sema ping verify](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/run_sema_ping_verify.png)

### linux update_apt.yml

![run sema apt](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/run_sema_apt.png)

Success, we updated zabbix01


![run sema apt_Ok](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/run_sema_apt_ok.png)


Success


Status for playbooks

![status sema](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/status_sema.png)


# 2. Topology at this stage

```mermaid
graph TD
    subgraph Zone1 ["External Access public ip"]
        Internet["INTERNET<br/>(EXTERNAL REPOSITORIES)"]
    end

    subgraph Zone2 ["Zone 2.5: Controller Node (ansiblectr01 / Azure VM)"]
        subgraph Subnet1 ["Subnet 1 (iDMZ / Management) - zone 2.5<br/>Address range: 10.68.68.0/24"]
            direction TB
            ansiblectr01["ansiblectr01<br/>10.68.68.4<br/>Ansible Control Node & Semaphore<br/>Ubuntu 22.04, Apache, APT Cacher NG Proxy"]
            zabbix01["zabbix01<br/>IP: 10.68.68.5"]
            mysql01["mysql01<br/>IP: tbd<br/>---"]
        end
    end

    subgraph Zone2OT ["Subnet 2 (OT / Target) - zone 2.0"]
        direction TB
        subgraph Subnet2 ["Address range: 10.68.20.0/24"]
            zabbix02["zabbix02 Active proxy<br/>IP: tbd"]
            winVMs["20-30 WINDOWS VMs<br/>10.68.20.100+"]
        end
    end

    subgraph AdminNet ["Admin / IT Network Zone 3"]
        AdminPC["Admin PC/ Jump Server (now we use ssh to Azure ansiblectr01 via public ip)"]
    end

    Internet -->|HTTP HTTPS Port 80, 443| ansiblectr01
    AdminPC -->|TCP 80/443 Zabbix Web UI| zabbix01
    AdminPC -->|TCP 443 Semaphore Web UI| ansiblectr01
    AdminPC -->|TCP 22 SSH| ansiblectr01
    
    ansiblectr01 -->|APT Cache TCP 3142| zabbix01
    ansiblectr01 -->|TCP 22 Ansible Playbook| zabbix01
    
    ansiblectr01 -.->|TCP 22 Ansible Playbook| zabbix02
    zabbix01 -.->|TCP 10051 Active Push| zabbix02

```

This is the final set up (ip may change but the concept is the same)

![topology](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/topology.png)

# Set up the rest of the stack

## Create mysql01 and zabbix02

* Create mysql01 and add a extra datadisk with 32 GB

![disk](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/disk.png)

Vm mysql01 created 10.68.68.6

![vms1](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/vms1.png)

* Create zabbix02

![vms all](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/vms_all.png)

Azure vms

![azure_vms](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/azure_vms.png)

## No outbound to internet

Vms

![vms_nsg](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/vms_nsg.png)

Ansible

![vms_nsg_ansible](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/vms_nsg_ansible.png)

## Structure inventory/hosts.ini and align all configurations

```ini
[idmz_nodes]
zabbix01 ansible_host=10.68.68.5 ansible_user=azureuser  ansible_python_interpreter=/usr/bin/python3.14
mysql01 ansible_host=10.68.68.6 ansible_user=azureuser  ansible_python_interpreter=/usr/bin/python3.14

[ot_nodes]
zabbix02 ansible_host=10.68.20.4 ansible_user=azureuser

[idmz_nodes:vars]
ansible_connection=ssh

[ot_nodes:vars]
ansible_connection=ssh

[all:vars]
ansible_python_interpreter=auto_silent


```

### Add ssh keys for new hosts

> [!NOTE]  
> Highlights information that users should take into account, even when skimming.

```bash

# Copy SSH Public Key to mysql01
ssh-copy-id -i ~/.ssh/id_rsa.pub azureuser@10.68.68.6

ssh azureuser@10.68.68.6

# Copy SSH Public Key to zabbix02
ssh-copy-id -i ~/.ssh/id_rsa.pub azureuser@10.68.20.4

ssh azureuser@10.68.20.4
```

### Playbook linux yml update hosts and verify current templates

Update all templates with more hosts since we have added.

hosts: ot_nodes

Update

hosts: ot_nodes:idmz_nodes
```yml
---
# Version: 1.0.1
# Description: Ping validation playbook with privilege escalation explicitly disabled

- name: Verify Connectivity Across Purdue Lab Nodes
  hosts: ot_nodes:idmz_nodes
```

Run it

```bash
azureuser@ansiblectr01:~/io_ot_lab

ansible-playbook -i inventory/hosts.ini playbooks/ping_hosts.yml
```

log

```console
PLAY [Verify Connectivity Across Purdue Lab Nodes] *********************************************************************

TASK [Ping all inventory hosts] ****************************************************************************************
Thursday 12 November 2026  08:51:31 +0000 (0:00:00.011)       0:00:00.011 *****
ok: [mysql01]
ok: [zabbix01]
ok: [zabbix02]

PLAY RECAP *************************************************************************************************************
mysql01                    : ok=1    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
zabbix01                   : ok=1    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
zabbix02                   : ok=1    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0


TASKS RECAP ************************************************************************************************************
Thursday 12 November 2026  08:51:32 +0000 (0:00:01.167)       0:00:01.178 *****
===============================================================================
Ping all inventory hosts ---------------------------------------------------------------------------------------- 1.17s

PLAYBOOK RECAP *********************************************************************************************************
Playbook run took 0 days, 0 hours, 0 minutes, 1 seconds
```

## Run linux ping_hosts.yml Semaphore

It automatically picks up all our new hosts.

![sema ping](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/sema_ping.png)

### Playbook Linux verify_firewall_isolation.yml

verify isolation no internet for linux

![verify_iso](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/verify_iso.png)


### Playbook Linux configure_apt_proxy.yml

Now run cofigure proxy to apply to new nodes

![conf_proxy_new](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/conf_proxy_new.png)


### Playbook Linux update_apt.yml patch all hosts with one click

Now update all servers with the apt playbook.

![one_click_update](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/one_click_update.png)


All Playbooks are success and ready

![first_4_play](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/first_4_play.png)



## Playbook Configure a Dedicated Template per Host/Group (Recommended) in Semaphore

```bash
# ansible we can run
azureuser@ansiblectr01:~/io_ot_lab

# all vms
ansible-playbook -i inventory/hosts.ini playbooks/configure_apt_proxy.yml

# just one
ansible-playbook -i inventory/hosts.ini playbooks/configure_apt_proxy.yml --limit zabbix01
```
In Semaphore, templates are designed to be reusable workflows. Rather than manually typing --limit every time, the cleanest approach is to create distinct templates mapped to specific inventory groups or hosts:

1. Go to Templates and click New Template.

2. Name it something descriptive, such as Update APT - zabbix01 only.

3. Select your playbook (playbooks/update_apt.yml).

4. Select your Inventory (hosts.ini).

5. In the Limit field provided by Semaphore's template settings, enter your specific host or group name (e.g., zabbix01 or ot_nodes).

6. Click Save.

Verification: Launching this template automatically applies the limit without requiring manual command-line flags.

## Semaphore statistic


![stats](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/stats.png)

![stats2](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/stats2.png)


Semaphore does not include a real-time monitoring dashboard or continuous health-status tracking for hosts. Because Semaphore is an automation and orchestration platform rather than a monitoring system, it evaluates host status based on playbook execution results.

Host statuses and health are tracked and viewed in Semaphore through specific mechanisms:

* Task Execution Recaps: Every time you run a playbook template (such as ping_hosts.yml or update_apt.yml), Semaphore captures the standard Ansible output. In the task log, you can view the PLAY RECAP for every run, which explicitly reports whether each host returned ok, changed, unreachable, or failed.

* Inventory Inspection: You can view your configured static inventory (hosts.ini) and check which hosts are mapped under your projects, but this displays configuration definitions rather than live operational metrics.

For continuous real-time host status, performance metrics, and alerting in your lab architecture, that role is handled by your Zabbix infrastructure (zabbix01 and zabbix02), while Semaphore handles running on-demand or scheduled automation playbooks.

# Playbooks with Ansible (Now we can really start)

Now all the configuration and setup is done

* ssh works
* Ping works
* Linux updates with apt cacher ng works
* All nodes are isolated with no internet access

# 3. Topology at this stage

```mermaid
graph TD
    subgraph Zone1 ["External Access public ip"]
        Internet["INTERNET<br/>(EXTERNAL REPOSITORIES)"]
    end

    subgraph Zone2 ["Zone 2.5: Controller Node (ansiblectr01 / Azure VM)"]
        subgraph Subnet1 ["Subnet 1 (iDMZ / Management) - zone 2.5<br/>Address range: 10.68.68.0/24"]
            direction TB
            ansiblectr01["ansiblectr01<br/>10.68.68.4<br/>Ansible Control Node & Semaphore<br/>Ubuntu 22.04, Apache, APT Cacher NG Proxy"]
            zabbix01["zabbix01<br/>IP: 10.68.68.5"]
            mysql01["mysql01<br/>IP: 10.68.68.6"]
        end
    end

    subgraph Zone2OT ["Subnet 2 (OT / Target) - zone 2.0"]
        direction TB
        subgraph Subnet2 ["Address range: 10.68.20.0/24"]
            zabbix02["zabbix02 Active proxy<br/>IP: 10.68.20.4"]
            winVMs["20-30 WINDOWS VMs<br/>10.68.20.100+"]
        end
    end

    subgraph AdminNet ["Admin / IT Network Zone 3"]
        AdminPC["Admin PC/ Jump Server (SSH to Azure ansiblectr01 via public IP)"]
    end

    Internet -->|HTTP HTTPS Port 80, 443| ansiblectr01
    AdminPC -->|TCP 80/443 Zabbix Web UI| zabbix01
    AdminPC -->|TCP 443 Semaphore Web UI| ansiblectr01
    AdminPC -->|TCP 22 SSH| ansiblectr01
    
    ansiblectr01 -->|APT Cache TCP 3142| zabbix01
    ansiblectr01 -->|APT Cache TCP 3142| mysql01
    ansiblectr01 -->|TCP 22 Ansible Playbook| zabbix01
    ansiblectr01 -->|TCP 22 Ansible Playbook| mysql01
    
    ansiblectr01 -.->|APT Cache TCP 3142| zabbix02
    ansiblectr01 -.->|TCP 22 Ansible Playbook| zabbix02
    zabbix01 -.->|TCP 10051 Active Push| zabbix02
```


## Update inventory/host.ini


```ini
# Version: 2.0.0
# Description: Multi-zone Ansible static inventory defining topological zones, functional roles, and connection parameters.

[control_node]
ansiblectr01 ansible_host=10.68.68.4 ansible_user=azureuser ansible_python_interpreter=/usr/bin/python3.14 ansible_connection=local

[idmz_nodes]
zabbix01 ansible_host=10.68.68.5 ansible_user=azureuser ansible_python_interpreter=/usr/bin/python3.14
mysql01 ansible_host=10.68.68.6 ansible_user=azureuser ansible_python_interpreter=/usr/bin/python3.14

[ot_nodes]
zabbix02 ansible_host=10.68.20.4 ansible_user=azureuser

[db_servers]
mysql01 ansible_host=10.68.68.6 ansible_user=azureuser ansible_python_interpreter=/usr/bin/python3.14

[zabbix_servers]
zabbix01 ansible_host=10.68.68.5 ansible_user=azureuser ansible_python_interpreter=/usr/bin/python3.14

[zabbix_proxies]
zabbix02 ansible_host=10.68.20.4 ansible_user=azureuser ansible_python_interpreter=/usr/bin/python3.14

[idmz_nodes:vars]
ansible_connection=ssh

[ot_nodes:vars]
ansible_connection=ssh

[all:vars]
ansible_python_interpreter=auto_silent

[io_ot_lab:children]
idmz_nodes
ot_nodes
```

🔵 [control_node]: Groups the local Ansible controller node so that playbooks can execute locally via loopback connections without unnecessary network overhead.

🔵 [idmz_nodes]: Groups all internal Demilitarized Zone management servers together to manage shared security policies and local software repositories cleanly.

🔵 [ot_nodes]: Groups all Operational Technology network targets together to isolate industrial systems from management traffic boundaries.

🔵 [db_servers]: Groups database instances like MySQL so database-specific deployment and tuning playbooks target only relational storage hosts.

🔵 [zabbix_servers]: Groups core Zabbix monitoring servers together to target application-specific updates and configuration management tasks.

🔵 [zabbix_proxies]: Groups Zabbix proxy nodes to streamline data collection routing across segregated network boundaries.

🔵 [idmz_nodes:vars]: Assigns shared SSH connection parameters specifically to management zone hosts to guarantee correct remote transport behavior.

🔵 [ot_nodes:vars]: Applies specific OT network connection settings to target nodes to enforce appropriate transport rules across firewalls.

🔵 [all:vars]: Defines global variables inherited across every inventory host to ensure uniform Python interpreter settings without redundant configuration.

🔵[io_ot_lab:children]: Combines multiple sub-groups into a unified parent group to let you run playbooks across the entire laboratory infrastructure with a single target reference.

## Playbook get_linux_version.yml

```bash

ansible-playbook -i inventory/hosts.ini playbooks/get_linux_version.yml
```


## Playbook linux mount_datadrive_check.yml


Now we can use the mapping in hosts.ini to only target our host in the playbook.

🔵 [db_servers]: Groups database instances like MySQL so database-specific deployment and tuning playbooks target only relational storage hosts.

🔵 you can target the group db_servers directly since mysql01 is already a member of that group

```bash
azureuser@ansiblectr01:~/io_ot_lab

cd io_ot_lab/

# if the play is ok, remove --check with --diff and or --limit

ansible-playbook -i inventory/hosts.ini playbooks/mount_datadrive_check.yml

```

log

```console
PLAY [Check mount secondary data drive] ********************************************************************************

TASK [Gathering Facts] *************************************************************************************************
Sunday 15 November 2026  10:59:57 +0000 (0:00:00.011)       0:00:00.011 *******
ok: [mysql01]

TASK [Gather block device information] *********************************************************************************
Sunday 15 November 2026  10:59:59 +0000 (0:00:01.269)       0:00:01.281 *******
ok: [mysql01]

TASK [Display available block devices] *********************************************************************************
Sunday 15 November 2026  10:59:59 +0000 (0:00:00.535)       0:00:01.816 *******
ok: [mysql01] => {
    "msg": [
        "NAME     SIZE FSTYPE MOUNTPOINTS",
        "sda       30G        ",
        "├─sda1  28.9G ext4   /",
        "├─sda13 1023M ext4   /boot",
        "├─sda14    4M        ",
        "└─sda15  106M vfat   /boot/efi",
        "sdb        8G        ",
        "└─sdb1     8G ext4   /mnt",
        "sdc       16G        "
    ]
}

PLAY RECAP *************************************************************************************************************
mysql01                    : ok=3    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0


TASKS RECAP ************************************************************************************************************
Sunday 15 November 2026  10:59:59 +0000 (0:00:00.027)       0:00:01.843 *******
===============================================================================
Gathering Facts ------------------------------------------------------------------------------------------------- 1.27s
Gather block device information --------------------------------------------------------------------------------- 0.54s
Display available block devices --------------------------------------------------------------------------------- 0.03s

PLAYBOOK RECAP *********************************************************************************************************
Playbook run took 0 days, 0 hours, 0 minutes, 1 seconds

```

# Manually attach a data disk to a Linux VM UUID

> [!NOTE]  
> Highlights information that users should take into account, even when skimming.

This step is very risky to automate, we muste make sure that.

1. A disk is avaliable and we must find it
2. The disk we shall format must never be OS disk
3. It must hardcoded with UUID in fstab so it survies boot
4. The name will be datadrive1
5. Then do a boot to verify

https://learn.microsoft.com/en-us/azure/virtual-machines/linux/attach-disk-portal?tabs=scsi

# Playbook linux mount_datadrive_for_mysql_azure.yml (Azure spesific)


We need to dynamically find the target disk based on size and mount it to /mnt/datadrive1

Lets do this in steps

1. A disk is avaliable and we must find it
2. The disk we shall format must never be OS disk
3. It must hardcoded with UUID in fstab so it survies boot
4. The name will be datadrive1
5. Then do a boot to verify


```bash
azureuser@ansiblectr01:~/io_ot_lab

cd io_ot_lab/

# if the play is ok, remove --check with --diff and or --limit

ansible-playbook -i inventory/hosts.ini playbooks/mount_datadrive_for_mysql_azure.yml --check NA

```

The error occurred because you ran the playbook with the --check (dry run) flag. When running in check mode, Ansible simulates the partitioning task (parted), but it does not actually create /dev/sda1 on the system.


## 2 Add prompt before executing Step 3 ansible.builtin.pause


```yml
    # =========================================================================
    # Interactive Confirmation Prompt before Step 3
    # =========================================================================
    - name: Confirm before proceeding to Step 3 (UUID extraction and mounting)
      ansible.builtin.pause:
        prompt: "Ready to proceed with Step 3: UUID extraction and mounting at /mnt/datadrive1. Enter 'yes' to continue or anything else to abort."
      register: confirmation_input

    - name: Abort playbook if user declined confirmation
      ansible.builtin.fail:
        msg: "Playbook execution aborted by user at Step 3 confirmation."
      when: confirmation_input.user_input | lower != 'yes'
```

#### We can add prompts to semaphore later, let's continue cli

Run without check mode (Live Execution): Since partition creation and formatting are idempotent or intended to apply changes, run the playbook normally without --check.


```bash
ansible-playbook -i inventory/hosts.ini playbooks/mount_datadrive_for_mysql_azure.yml

# We have already mounted it and we have the fstab step, run the check mount after reboot.

ansible-playbook -i inventory/hosts_azure.ini playbooks/mount_datadrive_check.yml

```

We have already mounted it, now lets run the check playbook
log
```console

PLAY [Check mount secondary data drive] ********************************************************************************

TASK [Gathering Facts] *************************************************************************************************
Sunday 22 November 2026  08:47:40 +0000 (0:00:00.043)       0:00:00.043 *******
ok: [mysql01]

TASK [Gather block device information] *********************************************************************************
Sunday 22 November 2026  08:47:43 +0000 (0:00:03.069)       0:00:03.112 *******
ok: [mysql01]

TASK [Display available block devices] *********************************************************************************
Sunday 22 November 2026  08:47:43 +0000 (0:00:00.520)       0:00:03.633 *******
ok: [mysql01] => {
    "msg": [
        "NAME     SIZE FSTYPE MOUNTPOINTS",
        "sda       30G        ",
        "├─sda1  28.9G ext4   /",
        "├─sda13 1023M ext4   /boot",
        "├─sda14    4M        ",
        "└─sda15  106M vfat   /boot/efi",
        "sdb        8G        ",
        "└─sdb1     8G ext4   /mnt",
        "sdc        8G        ",
        "└─sdc1     8G ext4   /data"
    ]
}

PLAY RECAP *************************************************************************************************************
mysql01                    : ok=3    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0


TASKS RECAP ************************************************************************************************************
Sunday 22 November 2026  08:47:43 +0000 (0:00:00.024)       0:00:03.658 *******
===============================================================================
Gathering Facts ------------------------------------------------------------------------------------------------- 3.07s
Gather block device information --------------------------------------------------------------------------------- 0.52s
Display available block devices --------------------------------------------------------------------------------- 0.02s

PLAYBOOK RECAP *********************************************************************************************************
```

It seems fine, azure can swap SDA, SDB tx but since we have done fstab, it is mapped to the UUID.


Semaphore

We commented this step put, Interactive Confirmation Prompt before Step 3 so we can run it in sempphore also.
Later we will use time with semaphore variables.


Lets inspect the disk

```bash
# we use our check playbook
ansible-playbook -i inventory/hosts.ini playbooks/mount_datadrive_check.yml

# or login to server

azureuser@mysql01:~$ lsblk
```

Log

```console
ok: [mysql01] => {
    "msg": [
        "NAME     SIZE FSTYPE MOUNTPOINTS",
        "sda       30G        ",
        "├─sda1  28.9G ext4   /",
        "├─sda13 1023M ext4   /boot",
        "├─sda14    4M        ",
        "└─sda15  106M vfat   /boot/efi",
        "sdb        8G        ",
        "└─sdb1     8G ext4   /mnt",
        "sdc        8G        ",
        "└─sdc1     8G ext4   /data"
    ]
}
```

Ok, this look fine.

## 3. Restart mysql01 and verify datadisk

Log

```console
ok: [mysql01] => {
    "msg": [
        "NAME     SIZE FSTYPE MOUNTPOINTS",
        "sda       30G        ",
        "├─sda1  28.9G ext4   /",
        "├─sda13 1023M ext4   /boot",
        "├─sda14    4M        ",
        "└─sda15  106M vfat   /boot/efi",
        "sdb        8G        ",
        "└─sdb1     8G ext4   /mnt",
        "sdc        8G        ",
        "└─sdc1     8G ext4   /data"
    ]
}
```

![mount_ok_2](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/mount_ok2.png)


## 4. Run the mount_datadrive_for_mysql_azure.yml with boot step


Azure didn't break anything—it just demonstrated the exact reason why static device names like /dev/sdc cannot be trusted.

The Issue: Linux storage device paths (such as /dev/sda or /dev/sdc) are not guaranteed to remain consistent across restarts or when data disks are detached and reattached.

Safe Fstab Configuration: Use the nofail or nobootwait parameters in /etc/fstab so that the virtual machine can still boot successfully even if a data disk fails to mount.

However, because your Ansible playbook uses dynamic discovery and binds via UUID, it solves this problem entirely.

https://learn.microsoft.com/en-us/troubleshoot/azure/virtual-machines/linux/troubleshoot-device-names-problems


Here is the finalized, fully robust playbook that completely eliminates kernel letter variables for the storage operations.

```bash
# mount and run it
ansible-playbook -i inventory/hosts.ini playbooks/mount_datadrive_for_mysql_azure_collections.yml
```

Log

```console

PLAY [Configure data disk storage at /data] ****************************************************************************

TASK [Gathering Facts] *************************************************************************************************
Sunday 22 November 2026  08:58:44 +0000 (0:00:00.011)       0:00:00.011 *******
ok: [mysql01]

TASK [Verify Azure LUN 0 symlink exists] *******************************************************************************
Sunday 22 November 2026  08:58:46 +0000 (0:00:01.845)       0:00:01.857 *******
ok: [mysql01]

TASK [Fail if Azure LUN 0 data disk is missing] ************************************************************************
Sunday 22 November 2026  08:58:46 +0000 (0:00:00.490)       0:00:02.348 *******
skipping: [mysql01]

TASK [Display resolved data disk LUN path] *****************************************************************************
Sunday 22 November 2026  08:58:46 +0000 (0:00:00.019)       0:00:02.367 *******
ok: [mysql01] => {
    "msg": "Successfully anchored to persistent Azure LUN 0 path: /dev/disk/azure/scsi1/lun0"
}

TASK [Ensure partition 1 exists on data disk] **************************************************************************
Sunday 22 November 2026  08:58:46 +0000 (0:00:00.022)       0:00:02.390 *******
ok: [mysql01]

TASK [Format data partition to ext4 if not already formatted] **********************************************************
Sunday 22 November 2026  08:58:47 +0000 (0:00:00.562)       0:00:02.952 *******
ok: [mysql01]

TASK [Confirm before proceeding to Step 3 (UUID extraction and mounting)] **********************************************
Sunday 22 November 2026  08:58:48 +0000 (0:00:00.536)       0:00:03.489 *******
[Confirm before proceeding to Step 3 (UUID extraction and mounting)]
Ready to proceed with Step 3: UUID extraction and mounting at /data. Enter 'yes' to continue or anything else to abort.:
ok: [mysql01]

TASK [Abort playbook if user declined confirmation] ********************************************************************
Sunday 22 November 2026  08:58:51 +0000 (0:00:03.313)       0:00:06.802 *******
skipping: [mysql01]

TASK [Get UUID of the data disk partition] *****************************************************************************
Sunday 22 November 2026  08:58:51 +0000 (0:00:00.043)       0:00:06.846 *******
ok: [mysql01]

TASK [Set fact for disk UUID] ******************************************************************************************
Sunday 22 November 2026  08:58:51 +0000 (0:00:00.481)       0:00:07.327 *******
ok: [mysql01]

TASK [Ensure /data mount point directory exists] ***********************************************************************
Sunday 22 November 2026  08:58:51 +0000 (0:00:00.045)       0:00:07.372 *******
changed: [mysql01]

TASK [Ensure persistent mount using UUID in fstab for /data] ***********************************************************
Sunday 22 November 2026  08:58:52 +0000 (0:00:00.487)       0:00:07.860 *******
ok: [mysql01]

TASK [Reboot target node to test fstab mount survival across boots] ****************************************************
Sunday 22 November 2026  08:58:52 +0000 (0:00:00.497)       0:00:08.357 *******
skipping: [mysql01]

TASK [Verify mount point is active after reboot] ***********************************************************************
Sunday 22 November 2026  08:58:52 +0000 (0:00:00.044)       0:00:08.402 *******
ok: [mysql01]

TASK [Display mount verification result] *******************************************************************************
Sunday 22 November 2026  08:58:53 +0000 (0:00:00.387)       0:00:08.789 *******
ok: [mysql01] => {
    "msg": "Filesystem      Size  Used Avail Use% Mounted on\n/dev/sdc1       7.8G  2.1M  7.4G   1% /data"
}

PLAY RECAP *************************************************************************************************************
mysql01                    : ok=12   changed=1    unreachable=0    failed=0    skipped=3    rescued=0    ignored=0


TASKS RECAP ************************************************************************************************************
Sunday 22 November 2026  08:58:53 +0000 (0:00:00.025)       0:00:08.815 *******
===============================================================================
Confirm before proceeding to Step 3 (UUID extraction and mounting) ---------------------------------------------- 3.31s
Gathering Facts ------------------------------------------------------------------------------------------------- 1.85s
Ensure partition 1 exists on data disk -------------------------------------------------------------------------- 0.56s
Format data partition to ext4 if not already formatted ---------------------------------------------------------- 0.54s
Ensure persistent mount using UUID in fstab for /data ----------------------------------------------------------- 0.50s
Verify Azure LUN 0 symlink exists ------------------------------------------------------------------------------- 0.49s
Ensure /data mount point directory exists ----------------------------------------------------------------------- 0.49s
Get UUID of the data disk partition ----------------------------------------------------------------------------- 0.48s
Verify mount point is active after reboot ----------------------------------------------------------------------- 0.39s
Set fact for disk UUID ------------------------------------------------------------------------------------------ 0.05s
Reboot target node to test fstab mount survival across boots ---------------------------------------------------- 0.04s
Abort playbook if user declined confirmation -------------------------------------------------------------------- 0.04s
Display mount verification result ------------------------------------------------------------------------------- 0.03s
Display resolved data disk LUN path ----------------------------------------------------------------------------- 0.02s
Fail if Azure LUN 0 data disk is missing ------------------------------------------------------------------------ 0.02s

PLAYBOOK RECAP *********************************************************************************************************
```

Do the check book

```bash
ansible-playbook -i inventory/hosts_azure.ini playbooks/mount_datadrive_check.yml
```

log

```console
TASK [Display available block devices] *********************************************************************************
Sunday 22 November 2026  09:03:15 +0000 (0:00:00.502)       0:00:02.356 *******
ok: [mysql01] => {
    "msg": [
        "NAME     SIZE FSTYPE MOUNTPOINTS",
        "sda       30G        ",
        "├─sda1  28.9G ext4   /",
        "├─sda13 1023M ext4   /boot",
        "├─sda14    4M        ",
        "└─sda15  106M vfat   /boot/efi",
        "sdb        8G        ",
        "└─sdb1     8G ext4   /mnt",
        "sdc        8G        ",
        "└─sdc1     8G ext4   /data"
    ]
}

PLAY RECAP *************************************************************************************************************
mysql01                    : ok=3    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```


Unmount it 

```bash
azureuser@mysql01:~$
azureuser@mysql01:~$ sudo umount /data
azureuser@mysql01:~$ mount | grep data
azureuser@mysql01:~$
```

Re run the playbook

```bash
azureuser@ansiblectr01:~/ansible-io-ot-lab$

ansible-playbook -i inventory/hosts_azure.ini playbooks/mount_datadrive_for_mysql_azure_collections.yml

```
Rerun it again, now it will not boot


log

```console
PLAY [Configure data disk storage at /data] ****************************************************************************

TASK [Gathering Facts] *************************************************************************************************
Sunday 22 November 2026  09:05:24 +0000 (0:00:00.011)       0:00:00.011 *******
ok: [mysql01]

TASK [Verify Azure LUN 0 symlink exists] *******************************************************************************
Sunday 22 November 2026  09:05:25 +0000 (0:00:01.196)       0:00:01.208 *******
ok: [mysql01]

TASK [Fail if Azure LUN 0 data disk is missing] ************************************************************************
Sunday 22 November 2026  09:05:25 +0000 (0:00:00.478)       0:00:01.687 *******
skipping: [mysql01]

TASK [Display resolved data disk LUN path] *****************************************************************************
Sunday 22 November 2026  09:05:25 +0000 (0:00:00.019)       0:00:01.707 *******
ok: [mysql01] => {
    "msg": "Successfully anchored to persistent Azure LUN 0 path: /dev/disk/azure/scsi1/lun0"
}

TASK [Ensure partition 1 exists on data disk] **************************************************************************
Sunday 22 November 2026  09:05:25 +0000 (0:00:00.022)       0:00:01.729 *******
ok: [mysql01]

TASK [Format data partition to ext4 if not already formatted] **********************************************************
Sunday 22 November 2026  09:05:26 +0000 (0:00:00.533)       0:00:02.263 *******
ok: [mysql01]

TASK [Confirm before proceeding to Step 3 (UUID extraction and mounting)] **********************************************
Sunday 22 November 2026  09:05:26 +0000 (0:00:00.577)       0:00:02.840 *******
[Confirm before proceeding to Step 3 (UUID extraction and mounting)]
Ready to proceed with Step 3: UUID extraction and mounting at /data. Enter 'yes' to continue or anything else to abort.:
ok: [mysql01]

TASK [Abort playbook if user declined confirmation] ********************************************************************
Sunday 22 November 2026  09:05:30 +0000 (0:00:03.058)       0:00:05.898 *******
skipping: [mysql01]

TASK [Get UUID of the data disk partition] *****************************************************************************
Sunday 22 November 2026  09:05:30 +0000 (0:00:00.043)       0:00:05.942 *******
ok: [mysql01]

TASK [Set fact for disk UUID] ******************************************************************************************
Sunday 22 November 2026  09:05:30 +0000 (0:00:00.532)       0:00:06.474 *******
ok: [mysql01]

TASK [Ensure /data mount point directory exists] ***********************************************************************
Sunday 22 November 2026  09:05:30 +0000 (0:00:00.045)       0:00:06.519 *******
changed: [mysql01]

TASK [Ensure persistent mount using UUID in fstab for /data] ***********************************************************
Sunday 22 November 2026  09:05:31 +0000 (0:00:00.485)       0:00:07.005 *******
changed: [mysql01]

TASK [Reboot target node to test fstab mount survival across boots] ****************************************************
Sunday 22 November 2026  09:05:32 +0000 (0:00:01.298)       0:00:08.304 *******
changed: [mysql01]

TASK [Verify mount point is active after reboot] ***********************************************************************
Sunday 22 November 2026  09:05:55 +0000 (0:00:22.681)       0:00:30.985 *******
ok: [mysql01]

TASK [Display mount verification result] *******************************************************************************
Sunday 22 November 2026  09:05:56 +0000 (0:00:01.384)       0:00:32.370 *******
ok: [mysql01] => {
    "msg": "Filesystem      Size  Used Avail Use% Mounted on\n/dev/sdc1       7.8G  2.1M  7.4G   1% /data"
}

PLAY RECAP *************************************************************************************************************
mysql01                    : ok=13   changed=3    unreachable=0    failed=0    skipped=2    rescued=0    ignored=0


TASKS RECAP ************************************************************************************************************
Sunday 22 November 2026  09:05:56 +0000 (0:00:00.024)       0:00:32.394 *******
===============================================================================
Reboot target node to test fstab mount survival across boots --------------------------------------------------- 22.68s
Confirm before proceeding to Step 3 (UUID extraction and mounting) ---------------------------------------------- 3.06s
Verify mount point is active after reboot ----------------------------------------------------------------------- 1.38s
Ensure persistent mount using UUID in fstab for /data ----------------------------------------------------------- 1.30s
Gathering Facts ------------------------------------------------------------------------------------------------- 1.20s
Format data partition to ext4 if not already formatted ---------------------------------------------------------- 0.58s
Ensure partition 1 exists on data disk -------------------------------------------------------------------------- 0.53s
Get UUID of the data disk partition ----------------------------------------------------------------------------- 0.53s
Ensure /data mount point directory exists ----------------------------------------------------------------------- 0.49s
Verify Azure LUN 0 symlink exists ------------------------------------------------------------------------------- 0.48s
Set fact for disk UUID ------------------------------------------------------------------------------------------ 0.05s
Abort playbook if user declined confirmation -------------------------------------------------------------------- 0.04s
Display mount verification result ------------------------------------------------------------------------------- 0.02s
Display resolved data disk LUN path ----------------------------------------------------------------------------- 0.02s
Fail if Azure LUN 0 data disk is missing ------------------------------------------------------------------------ 0.02s

PLAYBOOK RECAP *********************************************************************************************************
```

### Re run the mount_datadrive_for_mysql_azure_collections.yml

> [!NOTE]  
> Highlights information that users should take into account, even when skimming.

Now there will be no changes when we run it.

```bash
# Lest run it 2 times and put the log below, view time stamp
ansible-playbook -i inventory/hosts_azure.ini playbooks/mount_datadrive_for_mysql_azure_collections.yml
```

log

```console
PLAY RECAP *************************************************************************************************************
mysql01                    : ok=12   changed=0    unreachable=0    failed=0    skipped=3    rescued=0    ignored=0


TASKS RECAP ************************************************************************************************************
Sunday 22 November 2026  09:07:14 +0000 (0:00:00.025)       0:00:09.848 *******


PLAY RECAP *************************************************************************************************************
mysql01                    : ok=12   changed=0    unreachable=0    failed=0    skipped=3    rescued=0    ignored=0


TASKS RECAP ************************************************************************************************************
Sunday 22 November 2026  09:09:11 +0000 (0:00:00.025)       0:00:07.957 *******


```

Lest put comments on the prompt section Interactive Confirmation Prompt before Step 3 (CLI vs Semaphore Survey)

So we can run it in semeaphore.

### The output from blkid and findmnt confirms that your storage configuration is working exactly as designed to handle Azure's device letter shuffling.

```bash

azureuser@mysql01

# Check all block IDs and UUIDs:
sudo blkid
/dev/sdb1: UUID="3860a288-2e11-421e-8c98-21af4c26b23e" BLOCK_SIZE="4096" TYPE="ext4" PARTUUID="4ad8c561-01"
/dev/sdc1: UUID="0cb1edea-689d-4f8d-a669-50771ea9c493" BLOCK_SIZE="4096" TYPE="ext4" PARTUUID="57e46430-01"
/dev/sda15: LABEL_FATBOOT="UEFI" LABEL="UEFI" UUID="5353-05B6" BLOCK_SIZE="512" TYPE="vfat" PARTUUID="8e3b5471-519b-4639-aed0-b1ed4db4a849"
/dev/sda1: LABEL="cloudimg-rootfs" UUID="e35d8284-eb05-4a00-98b3-487a131894eb" BLOCK_SIZE="4096" TYPE="ext4" PARTLABEL="cloudimg-rootfs" PARTUUID="98952342-930d-4591-9893-b9eb526e5ae6"
/dev/sda13: LABEL="BOOT" UUID="3312e900-936e-4190-941c-35a3a1610664" BLOCK_SIZE="4096" TYPE="ext4" PARTUUID="a5047308-8902-4370-a1cc-f91de25f279c"
/dev/sda14: PARTUUID="fbe7b93c-189f-4ed3-88ae-940112b729fe"

# Check active mounts:
findmnt /data
TARGET SOURCE    FSTYPE OPTIONS
/data  /dev/sdc1 ext4   rw,noatime

```

What Just Happened

1. Device Letter Shuffling: During the reboot, Azure's SCSI subsystem re-enumerated the device letters, moving your data disk from /dev/sda (on the previous boot) to /dev/sdc (on this boot).

2. UUID Resilience in Action: Because your playbook configured /etc/fstab using the partition's permanent filesystem UUID rather than a static device path, the Linux kernel ignored the letter change, successfully found the correct partition (/dev/sdc1), and mounted it at /data with the full 16 GiB capacity.


```bash
azureuser@mysql01

# Verification: Should output /data backed by ext4 with rw,noatime options.
findmnt /data

# Verification: Should report the full 16G capacity with ~15G available.
df -h /data/
```

Version 3.8.0 is the correct and fully robust playbook for configuring Azure data disks.


No, the Azure LUN path (/dev/disk/azure/...) will not work on VMware (ESXi/vSphere) or KVM.

Yes, maintaining two separate playbooks—or structuring a single playbook with conditional platform tasks—is the cleanest and most robust approach when managing infrastructure across multiple hypervisors like Azure and KVM/VMware.


# Set up github integration on ansiblectr01 for git pull origin main

Do Git clone git@github.com:spawnmarvel/ansible-io-ot-lab, so we can do git git pull orgin main from ansiblectr01

It is better to push new playbooks to github and get them on ansiblectr01, then we always have the latest version for this demo.

```bash
azureuser@ansiblectr01:~$ cd ~/.ssh/

# get the id
cat id_rsa.pub

```

![rsa](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/rsa.png)


Clone it and get all files


```bash

azureuser@ansiblectr01:~$ git clone git@github.com:spawnmarvel/ansible-io-ot-lab.git
Cloning into 'ansible-io-ot-lab'...
remote: Enumerating objects: 107, done.
remote: Counting objects: 100% (107/107), done.
remote: Compressing objects: 100% (91/91), done.
remote: Total 107 (delta 29), reused 89 (delta 14), pack-reused 0 (from 0)
Receiving objects: 100% (107/107), 5.52 MiB | 6.75 MiB/s, done.
Resolving deltas: 100% (29/29), done.

```

Now you can do change in VSC local and push to github and pull to ansiblectr01


```bash
azureuser@ansiblectr01:~$ cd ansible-io-ot-lab/
azureuser@ansiblectr01:~/ansible-io-ot-lab$ git pull origin main
From github.com:spawnmarvel/ansible-io-ot-lab
 * branch            main       -> FETCH_HEAD
Already up to date.

azureuser@ansiblectr01:~/ansible-io-ot-lab$ ls
ansible.cfg  images  inventory  playbooks  quickguides  readme.md

```

# Update Semaphore to use ansible-io-ot-lab and not io_io_lab folder

Settings in Ui

* Repository was /home/azureuser/io_ot_lab 
* * /home/azureuser/ansible-io-ot-lab

* Inventory was inventory/hosts.ini 
* * Keep

* Task Templates was playbooks/configure_apt_proxy.yml
* Keep


![sema_ok](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/sema_ok.png)


# Pause and inspect all playbooks with comments

> [!NOTE]  
> Highlights information that users should take into account, even when skimming.


At this point we have done many things, let's:


1. Comment all our playbooks
2. Understand all functions we have used

We update the quickguides/ansible_quickguide for this

# Introduction to Enterprise Ansible Scalability

Ok, we have done a lot, let's sit back for some moments and recap and go into the right direction.

Up to this point, our proof-of-concept has relied on flat, linear playbooks containing tasks and inline variables. 

While this is efficient for bootstrapping and basic operations (like updating packages or mounting a secondary disk), scaling up to install MySQL 8.4 LTS, Zabbix Server, Zabbix Proxies, and configuring Windows VMs requires a more structured, production-grade approach.

Before diving into the full software stack deployment, adopting core enterprise Ansible patterns—specifically Roles, Templates, Handlers, and Vault—will keep your code clean, modular, and maintainable.

## 1. Ansible Roles (Modular Structure)

> [!NOTE]  
> Highlights information that users should take into account, even when skimming.


Instead of cramming every task for MySQL or Zabbix into a single massive playbook, Ansible Roles allow you to break your automation down into logical, reusable directory structures.


```txt
roles/
└── mysql/
    ├── tasks/
    │   └── main.yml
    ├── handlers/
    │   └── main.yml
    ├── templates/
    │   └── my.cnf.j2
    ├── vars/
    │   └── main.yml
    └── defaults/
        └── main.yml
```
Why use it? It allows the database team, network team, and monitoring team to write and maintain their own isolated roles without stepping on each other's code, which can then be called cleanly from a master playbook:

Example

```bash
cat playbooks/roles/mysql/defaults/main.yml

```
```yml
---
# Version: 1.0.0
# Description: Default variables for MySQL role deployment.

mysql_root_password: "SecureLabRootPassword123!"
zabbix_password: "ZabbixSecurePassword123!"
mysql_bind_address: "0.0.0.0"
mysql_port: 3306

```
```bash
cat playbooks/roles/mysql/handlers/main.yml

```

```yml
---
# Version: 1.1.0
# Description: Handlers for MySQL and AppArmor services.

- name: Reload AppArmor service
  ansible.builtin.service:
    name: apparmor
    state: restarted

- name: Restart MySQL
  ansible.builtin.service:
    name: mysql
    state: restarted
    enabled: true


```

```bash
cat playbooks/roles/mysql/tasks/main.yml

```

```yml
---
# Version: 2.0.3
# Description: Complete and robust Ansible task file for installing, migrating, securing, and configuring MySQL 8.4 LTS with persistent /data/mysql storage.

```

```bash
cat playbooks/roles/mysql/templates/override.cnf.j2

```

```ini
# Version: 1.0.0
# Description: MySQL custom configuration override template.

[mysqld]
bind-address = {{ mysql_bind_address }}
port = {{ mysql_port }}
datadir = /data/mysql
```

```bash
cat playbooks/roles/mysql/vars
# empty
```

The playbook that calls mysql folder content

```bash
cat playbooks/deploy_mysql.yml
```

```yml
---
# Version: 1.0.0
# Description: Master playbook to deploy the MySQL role across database servers.

- name: Deploy Secure MySQL Database Server
  hosts: db_servers_mysql
  become: true
  # Note: This playbook deploys the MySQL role to all hosts in the db_servers_mysql group, ensuring that the MySQL database server is installed, secured, and configured properly.
  roles:
    - mysql

```


## 2. Jinja2 Templates (.j2)

When installing complex software like MySQL or Zabbix, configuration files (my.cnf, zabbix_server.conf, zabbix_proxy.conf) cannot be static static text files. They need to dynamically adapt based on host IPs, memory limits, or inventory variables.

Ansible uses the Jinja2 templating engine. Instead of using the copy module with static text, you use the template module:


```yml
- name: Deploy Zabbix Server configuration file
  ansible.builtin.template:
    src: zabbix_server.conf.j2
    dest: /etc/zabbix/zabbix_server.conf
    owner: root
    group: zabbix
    mode: '0640'
  notify: Restart Zabbix Server

```

## 3. Handlers (Event-Driven Service Restarts)

Configuration changes should only trigger service restarts if a file or setting actually changes. Running systemctl restart mysql on every single playbook run is bad practice.

## 4. Ansible Vault (Secure Secret Management)

As you deploy MySQL databases and Zabbix integrations, your playbooks and inventory will require sensitive data such as database root passwords, API tokens, and Windows administrator credentials.

## 5. Custom Facts and Block/Rescue Error Handling

Block / Rescue / Always: For complex deployments (like setting up a database schema or handling Windows reboots), you can wrap tasks in programming-style try/catch blocks to gracefully handle errors or execute cleanup steps if a task fails.

Custom Facts: You can gather environment-specific variables dynamically during the execution phase to make playbooks self-tuning based on available memory or CPU cores.

# Let's start Enterprise Ansible Scalability

## Playbook deploy_mysql_zabbix_8_4.yml with Roles --check or limit or hosts:groups

### 1 Role Directory Structure
Create the following directory layout inside your repository root (roles/mysql/):

A standard role organizes tasks, variables, defaults, templates, files, and handlers into a dedicated subfolder:

```bash

azureuser@ansiblectr01:

cd ansible-io-ot-lab/

ls

ansible-io-ot-lab\playbooks\roles\mysql

Mode                 LastWriteTime         Length Name
----                 -------------         ------ ----
d----          13.11.2026    21:55                defaults
d----          13.11.2026    21:55                handlers
d----          13.11.2026    21:55                tasks
d----          13.11.2026    21:55                templates
d----          13.11.2026    21:55                vars

```

1. Role Configuration and Tasks
   
* roles/mysql/defaults/main.yml
  
2. Defines default variables for the root password and binding address.

* roles/mysql/handlers/main.yml
  
3. Handles event-driven service restarts when configuration files are modified.

* roles/mysql/templates/override.cnf.j2
  
4. Configures custom binding and paths for the server.

* roles/mysql/tasks/main.yml
  
Performs the package installation, secures the installation, applies custom config, and ensures the service is running.



```bash
azureuser@ansiblectr01:~/ansible-io-ot-lab

# pull files
 git pull origin main
remote: Enumerating objects: 18, done.
remote: Counting objects: 100% (18/18), done.
remote: Compressing objects: 100% (7/7), done.
# [...]

# list files and folders
azureuser@ansiblectr01:~/ansible-io-ot-lab/playbooks$ ls
configure_apt_proxy.yml  mount_datadrive.yml        roles
deploy_mysql_zabbix_8_4.yml         mount_datadrive_check.yml  update_apt.yml
get_linux_version.yml    ping_hosts.yml             verify_firewall_isolation.yml
```

The directory structure is fully populated and correctly aligned with the roles/ directory containing your MySQL setup.

### 2. playbooks/deploy_mysql_avaliable.yml

Let's run our playbook for check candidate on ubunt 26.04, mysql is shipped default!

```bash
ansible-playbook -i inventory/hosts.ini playbooks/deploy_mysql_avaliable.yml
```

log
```console
[...]

TASK [Check if mysql-server package is available in apt cache] *******************************
Friday 13 November 2026  21:13:52 +0000 (0:00:10.090)       0:00:12.179 *******
ok: [mysql01]

TASK [Display available MySQL package versions] **********************************************
Friday 13 November 2026  21:13:52 +0000 (0:00:00.559)       0:00:12.738 *******
ok: [mysql01] => {
    "msg": [
        "mysql-server:",
        "  Installed: (none)",
        "  Candidate: 8.4.13-0ubuntu0.26.04.2",
        "  Version table:",
        "     8.4.13-0ubuntu0.26.04.2 500",
        "        500 http://azure.archive.ubuntu.com/ubuntu resolute-updates/main amd64v3 Packages",
        "        500 http://azure.archive.ubuntu.com/ubuntu resolute-security/main amd64v3 Packages",
        "     8.4.8-0ubuntu1 500",
        "        500 http://azure.archive.ubuntu.com/ubuntu resolute/main amd64v3 Packages"
    ]
}
```

* Package Availability: MySQL 8.4 LTS (8.4.13-0ubuntu0.26.04.2) is fully available via the apt repository cache.

* Service State: Confirmed as not yet installed.

* Storage Mount: The secondary data volume (/dev/sda1) is perfectly partitioned, formatted, and mounted at /var/lib/mysql with 30GB of available space ready for database operations.


To allow remote hosts (such as zabbix01 at 10.68.68.5) to connect to your MySQL server (mysql01), two things are required:

1. Network Binding: The MySQL daemon must listen on network interfaces rather than just loopback. We already handled this in our override template (roles/mysql/templates/override.cnf.j2) by setting bind-address = 0.0.0.0.

2. User Privileges: MySQL user accounts must be granted access from remote hosts (either a specific IP like 10.68.68.5, a subnet like 10.68.68.%, or globally via %).

### 3. playbooks/deploy_mysql_zabbix_8_4.yml --limit mysql01 --check --diff


Run in check mode
```bash
ansible-playbook -i inventory/hosts_azure.ini playbooks/deploy_mysql_zabbix_8_4.yml --limit mysql01 --check --diff


```


log

```console
PLAY RECAP *************************************************************************************************************
mysql01                    : ok=6    changed=1    unreachable=0    failed=1    skipped=1    rescued=0    ignored=0
```

In --check mode, Ansible simulates the Install MySQL server package task without actually installing mysql-server. Because the package isn't installed yet on mysql01, the mysql system user and group do not exist on the machine—causing chown (owner: mysql, group: mysql) to fail when creating /data/mysql.

Now deploy it

```bash

ansible-playbook -i inventory/hosts.ini playbooks/deploy_mysql_zabbix_8_4.yml --limit mysql01
```
log

```console
PLAY RECAP *************************************************************************************************************
mysql01                    : ok=22   changed=12   unreachable=0    failed=0    skipped=3    rescued=0    ignored=0


TASKS RECAP ************************************************************************************************************
Sunday 22 November 2026  09:48:59 +0000 (0:00:00.042)       0:00:46.791 *******
===============================================================================
mysql : Install MySQL server package --------------------------------------------------------------------------- 28.37s
mysql : Ensure MySQL service is restarted if configuration changed ---------------------------------------------- 4.00s
mysql : Stop MySQL service before migrating data directory ------------------------------------------------------ 2.41s
mysql : Migrate default MySQL data directory to persistent storage using rsync ---------------------------------- 1.94s
Gathering Facts ------------------------------------------------------------------------------------------------- 1.87s
mysql : Apply custom MySQL configuration override pointing to datadir ------------------------------------------- 0.83s
mysql : Reload AppArmor service to apply new rules -------------------------------------------------------------- 0.78s
mysql : Ensure MySQL service is started and enabled ------------------------------------------------------------- 0.58s
mysql : Ensure parent /data directory exists with correct permissions ------------------------------------------- 0.49s
mysql : Check if default MySQL system database exists in package path ------------------------------------------- 0.49s
mysql : Create root user for 127.0.0.1 and ::1 ------------------------------------------------------------------ 0.48s
mysql : Update AppArmor profile to allow access to custom datadir ----------------------------------------------- 0.48s
mysql : Create remote-accessible Zabbix database user and database ---------------------------------------------- 0.43s
mysql : Check if test database exists --------------------------------------------------------------------------- 0.40s
mysql : Check if root password is already configured ------------------------------------------------------------ 0.40s
mysql : Check if anonymous MySQL users exist -------------------------------------------------------------------- 0.40s
mysql : Check if Zabbix database user exists -------------------------------------------------------------------- 0.39s
mysql : Ensure correct ownership and permissions on persistent MySQL data directory ----------------------------- 0.39s
mysql : Check if root@127.0.0.1 user exists and is configured --------------------------------------------------- 0.39s
mysql : Create persistent MySQL target directory ---------------------------------------------------------------- 0.39s

PLAYBOOK RECAP *********************************************************************************************************

```

Then we are done with installing myql, we introduced a lot of new key words.

You can read about them in the playbook comments.

#### Check AppArmor Reload Task Is Triggered --limit mysql01 --check --diff

That looks clean and exact—apparmor_profile_result is registered on blockinfile, the reload task only runs when apparmor_profile_result is changed, and check_mode: false is commented out on both so --check stays a true dry run.


Run deploy_mysql.yml --limit mysql01 --check --diff once to confirm both tasks report ok or skipping, and then a normal run to verify changed=0 on steady state.

```bash

ansible-playbook -i inventory/hosts_azure.ini playbooks/deploy_mysql_zabbix_8_4.yml --limit mysql01 --check --diff
```

```console
PLAY RECAP *************************************************************************************************************
mysql01                    : ok=8    changed=0    unreachable=0    failed=0    skipped=17   rescued=0    ignored=0


TASKS RECAP ************************************************************************************************************
Sunday 22 November 2026  10:06:09 +0000 (0:00:00.042)       0:00:09.475 *******
===============================================================================
Gathering Facts ------------------------------------------------------------------------------------------------- 1.92s
mysql : Install MySQL server package ---------------------------------------------------------------------------- 1.13s
mysql : Ensure MySQL service is started and enabled ------------------------------------------------------------- 0.80s
mysql : Apply custom MySQL configuration override pointing to datadir ------------------------------------------- 0.73s
mysql : Ensure correct ownership and permissions on persistent MySQL data directory ----------------------------- 0.49s
mysql : Check if default MySQL system database exists in package path ------------------------------------------- 0.49s
mysql : Check if root password is already configured ------------------------------------------------------------ 0.48s
mysql : Update AppArmor profile to allow access to custom datadir ----------------------------------------------- 0.48s
mysql : Check if MySQL system database is already initialized on persistent storage ----------------------------- 0.39s
mysql : Check if anonymous MySQL users exist -------------------------------------------------------------------- 0.38s
mysql : Check if root@127.0.0.1 user exists and is configured --------------------------------------------------- 0.38s
mysql : Create root user for 127.0.0.1 and ::1 ------------------------------------------------------------------ 0.38s
mysql : Check if test database exists --------------------------------------------------------------------------- 0.38s
mysql : Check if Zabbix database user exists -------------------------------------------------------------------- 0.38s
mysql : Create remote-accessible Zabbix database user and database ---------------------------------------------- 0.38s
mysql : Remove test database ------------------------------------------------------------------------------------ 0.04s
mysql : Remove anonymous MySQL users ---------------------------------------------------------------------------- 0.04s
mysql : Reload AppArmor service to apply new rules -------------------------------------------------------------- 0.03s
mysql : Ensure MySQL service is restarted if configuration changed ---------------------------------------------- 0.02s
mysql : Stop MySQL service before migrating data directory ------------------------------------------------------ 0.02s

PLAYBOOK RECAP *********************************************************************************************************
Playbook run took 0 days, 0 hours, 0 minutes, 9 seconds
```

Run deploy_mysql.yml --limit mysql01 without --check --diff next so you confirm a normal live run also lands at changed=0 and failed=0


```bash
ansible-playbook -i inventory/hosts_azure.ini playbooks/deploy_mysql_zabbix_8_4.yml --limit mysql01
```

log

```console

PLAY RECAP *************************************************************************************************************
mysql01                    : ok=13   changed=0    unreachable=0    failed=0    skipped=12   rescued=0    ignored=0


TASKS RECAP ************************************************************************************************************
Sunday 22 November 2026  10:08:11 +0000 (0:00:00.042)       0:00:09.427 *******
===============================================================================
Gathering Facts ------------------------------------------------------------------------------------------------- 1.91s
mysql : Install MySQL server package ---------------------------------------------------------------------------- 1.71s
mysql : Ensure MySQL service is started and enabled ------------------------------------------------------------- 0.81s
mysql : Apply custom MySQL configuration override pointing to datadir ------------------------------------------- 0.73s
mysql : Ensure correct ownership and permissions on persistent MySQL data directory ----------------------------- 0.50s
mysql : Check if root password is already configured ------------------------------------------------------------ 0.50s
mysql : Check if default MySQL system database exists in package path ------------------------------------------- 0.49s
mysql : Update AppArmor profile to allow access to custom datadir ----------------------------------------------- 0.48s
mysql : Check if anonymous MySQL users exist -------------------------------------------------------------------- 0.40s
mysql : Check if root@127.0.0.1 user exists and is configured --------------------------------------------------- 0.40s
mysql : Check if Zabbix database user exists -------------------------------------------------------------------- 0.40s
mysql : Check if test database exists --------------------------------------------------------------------------- 0.40s
mysql : Check if MySQL system database is already initialized on persistent storage ----------------------------- 0.39s
mysql : Remove test database ------------------------------------------------------------------------------------ 0.04s
mysql : Remove anonymous MySQL users ---------------------------------------------------------------------------- 0.04s
mysql : Ensure MySQL service is restarted if configuration changed ---------------------------------------------- 0.02s
mysql : Reload AppArmor service to apply new rules -------------------------------------------------------------- 0.02s
mysql : Set root password for MySQL root user on localhost ------------------------------------------------------ 0.02s
mysql : Create remote-accessible Zabbix database user and database ---------------------------------------------- 0.02s
mysql : Create root user for 127.0.0.1 and ::1 ------------------------------------------------------------------ 0.02s

PLAYBOOK RECAP *********************************************************************************************************
```

deploy_mysql.yml --limit mysql01 now finishes cleanly in ~9.4 seconds with ok=13, changed=0, failed=0, and skipped=12, including skipping the AppArmor reload cleanly when no profile change occurs.

#### Verify mysql as root and zabbix via ssh on localhost

We have not installed anything on zabbix01 yet, mysql client will come with zabbix, so lest check it.

```bash
# Since we created a root user with access only on localhost, w emust test it

ssh azureuser@10.68.68.6

sudo mysql
# Welcome to the MySQL monitor.  Commands end with ; or \g


```

sql

```sql
select user, host from mysql.user;
+------------------+-----------+
| user             | host      |
+------------------+-----------+
| zabbix           | %         |
| root             | 127.0.0.1 |
| root             | ::1       |
| debian-sys-maint | localhost |
| mysql.infoschema | localhost |
| mysql.session    | localhost |
| mysql.sys        | localhost |
| root             | localhost |
+------------------+-----------+


mysql -u zabbix -p'it-is-a-secret-not-this' -e "SELECT VERSION();"
mysql: [Warning] Using a password on the command line interface can be insecure.
+-------------------------+
| VERSION()               |
+-------------------------+
| 8.4.13-0ubuntu0.26.04.2 |
+-------------------------+

```


### 4. playbooks/check_mysql_zabbix_and_admin_auth.yml --limit mysql01 with var zabbix_password

Let's try to login and verfiy our zabbix user.

But we need to change step two steps.

1. Change defaults/main.yml

```yml
---
# Version: 1.0.0
# Description: Default variables for MySQL role deployment.

mysql_root_password: "it-is-a-secret-not-this-na"
# add this so we can reference it in new playbooks
zabbix_password: "it-is-a-secret-not-this"
mysql_bind_address: "0.0.0.0"
mysql_port: 3306
```

2. Update task/main.yml to use that reference zabbix_password

```yml

# [...]

- name: Create remote-accessible Zabbix database user and database
  ansible.builtin.command: >
    mysql -u root -p'{{ mysql_root_password }}' -e "CREATE USER IF NOT EXISTS 'zabbix'@'%' IDENTIFIED BY '{{ zabbix_password }}'; CREATE DATABASE IF NOT EXISTS zabbix CHARACTER SET utf8mb4 COLLATE utf8mb4_bin; GRANT ALL PRIVILEGES ON zabbix.* TO 'zabbix'@'%'; FLUSH PRIVILEGES;"
  when: zabbix_user_check.rc != 0 or zabbix_user_check.stdout == ""
  changed_when: true

# [...]
```
Now all playbooks can use that password and it works.

```bash
# Test deploy and check that is works, it does.
ansible-playbook -i inventory/hosts.ini playbooks/deploy_mysql_zabbix_8_4.yml --limit mysql01 --check

# Run deploy

ansible-playbook -i inventory/hosts.ini playbooks/deploy_mysql_zabbix_8_4.yml --limit mysql01

# Now back to verify user

ansible-playbook -i inventory/hosts.ini playbooks/check_mysql_zabbix_and_admin_auth.yml --limit mysql01
```


And the result is again success, view below.

login_mysql_user_zabbix.yml

```yml
---
# Version: 1.4.0
# Description: Login to MySQL as the Zabbix user to verify that the user has been created and can access the database.
# aspen
- name: Login to MySQL as Zabbix user
  hosts: db_servers
  become: true
  # here we are using vars_files to include the default variables from the mysql role, which contains the zabbix_password variable
  vars_files:
    - roles/mysql/defaults/main.yml
  tasks:
    - name: Print the Zabbix user password for debugging purposes
      ansible.builtin.debug:
        msg: "Zabbix user password is: {{ zabbix_password }}"
    - name: Try logging in to MySQL as the Zabbix user to verify access
      ansible.builtin.command: mysql -h 10.68.68.6 -u zabbix -p'{{ zabbix_password }}' -e "SELECT CURRENT_USER();"
      register: mysql_version_output
      failed_when: false
      changed_when: false

    - name: Print the output of the MySQL login attempt
      ansible.builtin.debug:
        msg: "MySQL login output: {{ mysql_version_output.stdout }}"

```

Here we learned to:

1. Reference roles/mysql/defaults/main.yml with the password
2. Use ansible.builtin.debug and print it
3. Capture SQL output and print it with same method


   
Result:

![logi mysql](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/login_mysql.png)


## playbooks/deploy_mysql_for_zabbix.yml --limit mysql01 Ansible Vault

What we did is bad, password in file....

To eliminate plain-text passwords from your repository, the industry-standard approach in Ansible is Ansible Vault. Vault allows you to encrypt sensitive variable files (like your role defaults or dedicated secret files) while keeping them fully transparent to Ansible during execution.

### 1. Encrypt Your Variables File (implemented)

If you want to encrypt your existing role defaults file (roles/mysql/defaults/main.yml), run the following command on your control node:

```bash

/home/azureuser/ansible-io-ot-lab/playbooks

# If you are currently in your project root (~/ansible-io-ot-lab), you do not need to cd into the playbooks directory. 
# Running the command from the root ensures Ansible finds the correct path to your role's defaults file.

pwd
/home/azureuser/ansible-io-ot-lab/playbooks
ansible-vault encrypt roles/mysql/defaults/main.yml

New Vault password:
Confirm New Vault password:
Encryption successful
```


> [!NOTE]  
> Highlights information that users should take into account, even when skimming.
> Ensure .vault_pass.txt is added to your .gitignore so it never gets committed to source control.

![ignore](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/ignore.png)


#### Option A: Interactive Prompt (Best for Manual Runs) --ask-vault-pass

Add the --ask-vault-pass flag when running your playbooks:

```bash
ansible-playbook -i inventory/hosts.ini playbooks/deploy_mysql.yml --ask-vault-pass
```

#### Option B: Vault Password File (Best for Automation / CI/CD) implemented

For automated pipelines or local convenience without repeated password prompts, you can store the vault password in a local file (e.g., .vault_pass.txt) and reference it:

1. Save your vault password to a local file:


```bash
echo "YourSuperSecretVaultPassword" > .vault_pass.txt
chmod 600 .vault_pass.txt
```

2. Add it to your ansible.cfg file under [defaults] so Ansible picks it up automatically:

```ini
[defaults]
vault_password_file = .vault_pass.txt
```

3. Run your playbooks normally without needing any extra flags:

```bash
ansible-playbook -i inventory/hosts.ini playbooks/deploy_mysql_for_zabbix.yml
```

Log

```console
PLAY RECAP *************************************************************************************************************
mysql01                    : ok=13   changed=0    unreachable=0    failed=0    skipped=12   rescued=0    ignored=0


TASKS RECAP ************************************************************************************************************
Sunday 22 November 2026  10:13:39 +0000 (0:00:00.042)       0:00:09.469 *******
===============================================================================
Gathering Facts ------------------------------------------------------------------------------------------------- 1.94s
mysql : Install MySQL server package ---------------------------------------------------------------------------- 1.74s
mysql : Ensure MySQL service is started and enabled ------------------------------------------------------------- 0.80s
mysql : Apply custom MySQL configuration override pointing to datadir ------------------------------------------- 0.72s
mysql : Ensure correct ownership and permissions on persistent MySQL data directory ----------------------------- 0.50s
mysql : Check if root password is already configured ------------------------------------------------------------ 0.49s
mysql : Check if default MySQL system database exists in package path ------------------------------------------- 0.49s
mysql : Update AppArmor profile to allow access to custom datadir ----------------------------------------------- 0.48s
mysql : Check if root@127.0.0.1 user exists and is configured --------------------------------------------------- 0.40s
mysql : Check if anonymous MySQL users exist -------------------------------------------------------------------- 0.40s
mysql : Check if test database exists --------------------------------------------------------------------------- 0.40s
mysql : Check if Zabbix database user exists -------------------------------------------------------------------- 0.40s
mysql : Check if MySQL system database is already initialized on persistent storage ----------------------------- 0.39s
mysql : Remove test database ------------------------------------------------------------------------------------ 0.04s
mysql : Remove anonymous MySQL users ---------------------------------------------------------------------------- 0.04s
mysql : Ensure MySQL service is restarted if configuration changed ---------------------------------------------- 0.02s
mysql : Reload AppArmor service to apply new rules -------------------------------------------------------------- 0.02s
mysql : Set root password for MySQL root user on localhost ------------------------------------------------------ 0.02s
mysql : Create root user for 127.0.0.1 and ::1 ------------------------------------------------------------------ 0.02s
mysql : Create remote-accessible Zabbix database user and database ---------------------------------------------- 0.02s

PLAYBOOK RECAP *********************************************************************************************************
```

#### Configure Semaphore with a Vault Password

To use Ansible Vault with Ansible Semaphore (the web UI automation platform), you do not type the password manually every time. Instead, you configure Semaphore with a Vault Password associated with your project or environment so it can automatically decrypt your encrypted files (roles/mysql/defaults/main.yml) when running playbooks.

1. Step 1: Create a Vault Password Store in Semaphore
  
In the Ansible Semaphore UI, "Login with password" is the correct key type to use for storing an Ansible Vault password.

2. Step 2: Attach the Vault Key to your playbooks
3. Add the vault key and build your playbook

# Reboot mysql01 and verify all playbooks before install zabbix

1. playbooks/ping_hosts.yml
2. playbooks/get_linux_version.yml
3. playbooks/update_apt.yml
4. playbooks/mount_datadrive_check.yml
5. playbooks/mount_datadrive_for_mysql_azure.yml
6. playbooks/deploy_mysql_check.yml
7. playbooks/deploy_mysql.yml
8. playbooks/login_mysql_user_zabbix.yml

## deploy_mysql_zabbix_8_4.yml information on multiple deploy bg1

It if fixed view:

```bash
ansible-playbook -i inventory/hosts.ini playbooks/deploy_mysql.yml

# 
roles/mysql/tasks/main.yml

# fixed app armor
```

# Azure IAC Bicep for Ansible lab

Lets create IAC with bicep for quick tear down and provision of the 3 vms

* zabbix01, zabbix02, mysql01, other vms in the future.

Then we can run the playbooks over and over and over again.

GOTO azure_iac_bicep_create_or_tear_down

# Azure IaC: Removed all nodes and ran Bicep

We deleted all vms, but not ansiblectr01 and made sure we can create them with Azure IaC Bicep.

Look in folder azure_iac_bicep_create_or_teardown

Deploy all three VMs into their dedicated Resource Groups:

```bash
azureuser@ansiblectr01:~/ansible-io-ot-lab$ 

bash azure_iac_bicep_create_or_tear_down/scripts/deploy.sh
```
Log

```console
Enter admin password for VMs:
Creating Resource Group: Rg-swc-mysql-01
Deploying mysql01.bicepparam into Rg-swc-mysql-01...
Name    State      Timestamp                         Mode         ResourceGroup
------  ---------  --------------------------------  -----------  ---------------
vm      Succeeded  2026-11-27T22:10:03.330457+00:00  Incremental  Rg-swc-mysql-01
Creating Resource Group: Rg-swc-zabbix-01
Deploying zabbix01.bicepparam into Rg-swc-zabbix-01...
Name    State      Timestamp                         Mode         ResourceGroup
------  ---------  --------------------------------  -----------  ----------------
vm      Succeeded  2026-11-27T22:10:40.342067+00:00  Incremental  Rg-swc-zabbix-01
Creating Resource Group: Rg-swc-zabbix-02
Deploying zabbix02.bicepparam into Rg-swc-zabbix-02...
Name    State      Timestamp                         Mode         ResourceGroup
------  ---------  --------------------------------  -----------  ----------------
vm      Succeeded  2026-11-27T22:11:46.882922+00:00  Incremental  Rg-swc-zabbix-02
All VM deployments completed.
```

## Test all current playbook 100% coverage

Now before we deploy zabbix and the rest of the stack, we make sure that all our playbooks works on fresh clean vms befor we proceed.

* ping_host.yml = passed
* get_linux_version = passed
* verify_firewall_isolation.yml = passed
* configure_apt_proxy.yml = passed
* update_apt.yml = passed = passed
* mount_datadrive_check.yml = passed
* mount_datadrive_for_mysql_azure_collections.yml = passed (with boot first time)
* mount_datadrive_check.yml = passed (fstab ok)
* deploy_mysql_check.yml = passed
* deploy_mysql_for_zabbix.yml = passed
* login_mysql_user_zabbix.yml = passed
* deploy_zabbix_server_no_role.yml = passed

# Playbook deploy_zabbix.yml --check or limit --syntax-check

## Requirements zabbix 7.0 LTS

With mysql01 fully deployed, hardened, and pre-seeded with the Zabbix database and remote user privileges, your database backend is completely ready for the Zabbix server

1. Mysql is deployed
2. Zabbix user and database is created

Whats missing:

1. Get .deb
2. dpkg -i .deb
3. install all
4. init database = done

5. Enable log_bin_trust_function_creators option

```sql
set global log_bin_trust_function_creators = 1;
```

6. import initial schema and data to mysql

7. Disable log_bin_trust_function_creators option

```sql
set global log_bin_trust_function_creators = 0;
```

8. Restart and enable all
9. Go to web admin http://host/zabbix

* https://www.zabbix.com/download?zabbix=7.0&os_distribution=ubuntu&os_version=26.04&components=server_frontend_agent_2&db=mysql&ws=apache


## test/deploy_zabbix_server_no_role_no_vault_7.yml --check or limit --syntax-check using vars

> [!NOTE]  
> Highlights information that users should take into account, even when skimming.

With mysql01 fully deployed, hardened, and pre-seeded with the Zabbix database and remote user privileges, your database backend is completely ready for the Zabbix server and proxy nodes.

Lets learn all about roles when we deploy zabbix (we did this for mysql), so lets NOT use them and build a big playbook with vars, when that works we have learned vars.

Roles are the production way for organizing big playbooks for reuse.

Let's use vars for now and pick up roles in the next playbook

Then we can start to make the roles/zabbix_server
```bash

azureuser@ansiblectr01:

cd ansible-io-ot-lab/

# if the play is ok, remove --check with --diff and or --limit, --syntax-check

ansible-playbook -i inventory/hosts.ini playbooks/test/deploy_zabbix_server_no_role_no_vault_7.yml

```

Vars comes here in the playbook
```yml
---
# Version: 1.0.0
# Author: aspen
# Description: Master playbook to deploy the zabbix server withoput using a role. 
# This playbook is designed to install and configure the Zabbix server on all hosts in the zabbix_servers group, 
# ensuring that the monitoring system is set up correctly and ready for use.
- name: Deploy zabbix server
  hosts: zabbix_servers
  become: true
  # vars before moving into more secure vault or role
  vars:
    zabbix_version: "7.0"
    ubuntu_release: "ubuntu26.04"
    zabbix_release_deb: "zabbix-release_latest_{{ zabbix_version }}+{{ ubuntu_release }}_all.deb"
    # [...]
  tasks:
  # [...]

```

Ok, we are half way there.

```console
PLAY [Deploy zabbix server] ********************************************************************************************

TASK [Gathering Facts] *************************************************************************************************
Sunday 29 November 2026  19:20:44 +0000 (0:00:00.011)       0:00:00.011 *******
ok: [zabbix01]

TASK [Check if zabbix-server package is installed] *********************************************************************
Sunday 29 November 2026  19:20:46 +0000 (0:00:01.904)       0:00:01.916 *******
ok: [zabbix01]

TASK [Print zabbix-server package installation status] *****************************************************************
Sunday 29 November 2026  19:20:48 +0000 (0:00:01.977)       0:00:03.894 *******
ok: [zabbix01] => {
    "msg": "Zabbix server package is installed: False"
}

TASK [Get the latest zabbix package and download on ansible control node] **********************************************
Sunday 29 November 2026  19:20:48 +0000 (0:00:00.035)       0:00:03.929 *******
ok: [zabbix01 -> localhost]

TASK [Copy the zabbix package to the target host on /tmp] **************************************************************
Sunday 29 November 2026  19:20:49 +0000 (0:00:01.225)       0:00:05.154 *******
ok: [zabbix01]

TASK [Install the zabbix package on the target host with apt deb] ******************************************************
Sunday 29 November 2026  19:20:50 +0000 (0:00:00.958)       0:00:06.113 *******
ok: [zabbix01]

TASK [install all packets for zabbix 7.0 LTS] **************************************************************************
Sunday 29 November 2026  19:20:53 +0000 (0:00:02.658)       0:00:08.772 *******
ok: [zabbix01]

TASK [Try logging in to MySQL as the Zabbix user to verify zabbix db exists] *******************************************
Sunday 29 November 2026  19:20:54 +0000 (0:00:01.002)       0:00:09.774 *******
ok: [zabbix01]

TASK [Print the output of the MySQL login attempt] *********************************************************************
Sunday 29 November 2026  19:20:55 +0000 (0:00:00.528)       0:00:10.302 *******
ok: [zabbix01] => {
    "msg": "rc=0 | stdout=Database\ninformation_schema\nperformance_schema\nzabbix | stderr=mysql: [Warning] Using a password on the command line interface can be insecure."
}

PLAY RECAP *************************************************************************************************************
zabbix01                   : ok=9    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0


TASKS RECAP ************************************************************************************************************
Sunday 29 November 2026  19:20:55 +0000 (0:00:00.046)       0:00:10.348 *******
===============================================================================
Install the zabbix package on the target host with apt deb ------------------------------------------------------ 2.66s
Check if zabbix-server package is installed --------------------------------------------------------------------- 1.98s
Gathering Facts ------------------------------------------------------------------------------------------------- 1.90s
Get the latest zabbix package and download on ansible control node ---------------------------------------------- 1.23s
install all packets for zabbix 7.0 LTS -------------------------------------------------------------------------- 1.00s
Copy the zabbix package to the target host on /tmp -------------------------------------------------------------- 0.96s
Try logging in to MySQL as the Zabbix user to verify zabbix db exists ------------------------------------------- 0.53s
Print the output of the MySQL login attempt --------------------------------------------------------------------- 0.05s
Print zabbix-server package installation status ----------------------------------------------------------------- 0.04s

PLAYBOOK RECAP *********************************************************************************************************
```

The missings parts are commented in the playbook at this moment in time.

Lest continue another day.

Day 2 lest do the rest.


```bash

azureuser@ansiblectr01:

cd ansible-io-ot-lab/

# if the play is ok, remove --check with --diff and or --limit, --syntax-check

ansible-playbook -i inventory/hosts.ini playbooks/test/deploy_zabbix_server_no_role_no_vault_7.yml

```


Log

```console
TASKS RECAP *******************************************************************************************************************************
Tuesday 01 December 2026  19:25:02 +0000 (0:00:02.534)       0:00:12.996 ******
===============================================================================
Start Zabbix server and agent processes -------------------------------------------------------------------------------------------- 2.53s
Check if zabbix-server package is installed ---------------------------------------------------------------------------------------- 1.97s
Gathering Facts -------------------------------------------------------------------------------------------------------------------- 1.77s
Configure zabbix server configuration file with database connection details -------------------------------------------------------- 1.66s
install all packets for zabbix 7.0 LTS --------------------------------------------------------------------------------------------- 1.13s
Check if /usr/share/zabbix-sql-scripts/mysql/server.sql.gz exists on the target host ----------------------------------------------- 0.62s
Try logging in to MySQL as the Zabbix user to verify zabbix db exists -------------------------------------------------------------- 0.55s
Check for existing zabbix tabeles in the database before importing the initial schema and data / idempotency check ----------------- 0.46s
Enable the Apache proxy module ----------------------------------------------------------------------------------------------------- 0.46s
On Mysql set global log_bin_trust_function_creators off ---------------------------------------------------------------------------- 0.45s
Do apche2ctl configtest to check for syntax errors in the Apache configuration ----------------------------------------------------- 0.44s
On Mysql set global log_bin_trust_function_creators on ----------------------------------------------------------------------------- 0.44s
On Mysql host import initial schema and data from the zabbix server package into the zabbix database ------------------------------- 0.11s
Print the output of the MySQL login attempt ---------------------------------------------------------------------------------------- 0.06s
Print the output of the MySQL log_bin_trust_function_creators ---------------------------------------------------------------------- 0.06s
Print the output of the MySQL import attempt --------------------------------------------------------------------------------------- 0.06s
Print the result of the stat check for server.sql.gz ------------------------------------------------------------------------------- 0.04s
Print the result of the apache2ctl configtest -------------------------------------------------------------------------------------- 0.04s
Print zabbix-server package installation status ------------------------------------------------------------------------------------ 0.04s
Get the latest zabbix package and download on ansible control node ----------------------------------------------------------------- 0.03s

PLAYBOOK RECAP ****************************************************************************************************************************
```

Login to zabbix01 and check that all is running

```bash
azureuser@zabbix01:~$ systemctl is-active zabbix-server.service zabbix-agent2.service apache2.service php8.5-fpm.service
active
active
active
active
```

## Use socat on ansiblectr01 (your jump/control host) and vist zabbix welcome

### socat must be started every time

> [!NOTE]  
> Highlights information that users should take into account, even when skimming.

Yes—running socat in your terminal like that is temporary. It stops as soon as you press Ctrl+C, close the SSH session, or reboot ansiblectr01, so you have to start it again whenever you want to check Zabbix via that relay.

Use socat on ansiblectr01 (your jump/control host) to forward a local port on ansiblectr01 to port 80 on zabbix01, then either browse http://<ansiblectr01-ip>:8080/zabbix directly or tunnel 8080 to your local machine over SSH.


Open NSG 8080 in Azure on ansiblectr01

```bash

azureuser@ansiblectr01:
sudo apt update
sudo apt install -y socat

# Replace <zabbix01-ip> with zabbix01's IP address (10.68.68.x) and run socat on ansiblectr01:
socat TCP-LISTEN:8080,bind=0.0.0.0,fork,reuseaddr TCP:10.68.68.5:80

# confirm socat is listening on port 8080 in second terminal or vist zabbix
ss -tlnp | grep 8080 
```

After visit zabbix, http://public-ip-ansiblectr01:8080/zabbix

```bash
azureuser@ansiblectr01:
socat TCP-LISTEN:8080,bind=0.0.0.0,fork,reuseaddr TCP:10.68.68.5:80
2026/12/01 19:31:54 socat[4365] E read(6, 0x5d00698ff000, 8192): Connection reset by peer
2026/12/01 19:31:54 socat[4366] E read(6, 0x5d00698ff000, 8192): Connection reset by peer
```

![zabbix_ok](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/zabbix_ok.png)


Configure zabbix in the gui and voila!

![zabbix_up](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/zabbix_up.png)


## test/deploy_zabbix_server_proxy_no_role_no_vault_7.yml --check or limit --syntax-check using vars

```bash

azureuser@ansiblectr01:

cd ansible-io-ot-lab/

cd playbooks/roles/zabbix_server/
ls
defaults  handlers  tasks  templates

# if the play is ok, remove --check with --diff and or --limit, --syntax-check

ansible-playbook -i inventory/hosts.ini playbooks/test/deploy_zabbix_server_proxy_no_role_no_vault_7.yml

```

```console
PLAY RECAP *************************************************************************************************************
zabbix02                   : ok=8    changed=0    unreachable=0    failed=0    skipped=3    rescued=0    ignored=0


TASKS RECAP ************************************************************************************************************
Friday 04 December 2026  14:29:21 +0000 (0:00:01.338)       0:00:08.315 *******
===============================================================================
Check if zabbix-proxy-sqlite3 is installed ---------------------------------------------------------------------- 1.77s
Gathering Facts ------------------------------------------------------------------------------------------------- 1.65s
Configure zabbix server proxy configuration file with database connection details ------------------------------- 1.54s
Start Zabbix server proxy agent processes ----------------------------------------------------------------------- 1.34s
install all packets for zabbix 7.0 LTS -------------------------------------------------------------------------- 1.01s
Set ownership and permissions for zabbix_proxy path ------------------------------------------------------------- 0.50s
Set permission for zabbix proxy.conf file ----------------------------------------------------------------------- 0.39s
Print zabbix-proxy-sqlite3 package installation status ---------------------------------------------------------- 0.03s
Get the latest zabbix package and download on ansible control node ---------------------------------------------- 0.03s
Copy the zabbix package to the target host on /tmp -------------------------------------------------------------- 0.03s
Install the zabbix package on the target host with apt deb ------------------------------------------------------ 0.03s

PLAYBOOK RECAP *********************************************************************************************************

```

Go to zabbix gui and configure the proxy.

Add a host with same name and use monitored by proxy and pick self

![proxy up](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/zabbix_proxy_up.png)

And add it to the front page.


![front page](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/front_page.png)





## configure_https_apache2_zabbix.yml --check or limit --syntax-check

## deploy_zabbix_server_7.yml --check or limit --syntax-check

Yes—all three parts can be automated with Ansible: the web frontend config file, the initial setup flag, and Zabbix users/passwords.

Now lets make a role where we do not login in the GUI after installing zabbix server, we do all steps in role.

Use roles/zabbix_server

```bash

azureuser@ansiblectr01:

cd ansible-io-ot-lab/

cd playbooks/roles/zabbix_server/
ls
defaults  handlers  tasks  templates

# if the play is ok, remove --check with --diff and or --limit, --syntax-check

ansible-playbook -i inventory/hosts.ini playbooks/deploy_zabbix_server.yml

```

## deploy_zabbix_server_proxy_7.yml --check or limit --syntax-check


Now lets make a role where we do all steps in role.

Use roles/zabbix_server

```bash

azureuser@ansiblectr01:

cd ansible-io-ot-lab/

cd playbooks/roles/zabbix_server/
ls
defaults  handlers  tasks  templates

# if the play is ok, remove --check with --diff and or --limit, --syntax-check

ansible-playbook -i inventory/hosts.ini playbooks/deploy_zabbix_server_proxy.yml

```


# Optimize Linux playbooks

# Windows new project ansible-io-ot-lab-windows

For windows navigate to that folder:

ansible-io-ot-lab-windows

1. Create the same folder structure
2. inventory, hosts.ini
3. ansible.cfg
4. playbooks

That way we separated IT OT Linux and Windows into two projects with each own configurations.




