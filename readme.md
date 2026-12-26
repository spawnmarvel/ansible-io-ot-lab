# Ansible stack in Azure Proof of Concept (PoC) for a IT/OT support department

Use Azure together with Ansible to build a POC for IT/OT Lab environment.

In this POC we use Azure so we can share a live demo from Azure simulating IT/OT environment.


The same lab was set up with:

KVM (for Kernel-based Virtual Machine) is a full virtualization solution for Linux on x86 hardware containing virtualization extensions (Intel VT or AMD-V). It consists of a loadable kernel module, kvm.ko, that provides the core virtualization infrastructure and a processor specific module, kvm-intel.ko or kvm-amd.ko.

Using KVM, one can run multiple virtual machines running unmodified Linux or Windows images. Each virtual machine has private virtualized hardware: a network card, disk, graphics adapter, etc.

KVM is open source software. The kernel component of KVM is included in mainline Linux, as of 2.6.20. The userspace component of KVM is included in mainline QEMU, as of 1.3. 

* https://github.com/spawnmarvel/kvm-lab/tree/main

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
  - [When to start using Ansible or IaC ?](#when-to-start-using-ansible-or-iac-)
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
  - [ansiblectr01\_setup linux](#ansiblectr01_setup-linux)
- [Playbooks linux baseline and setup monitoring stack](#playbooks-linux-baseline-and-setup-monitoring-stack)
  - [Executing playbooks](#executing-playbooks)
  - [Controlling playbook execution: strategies and more](#controlling-playbook-execution-strategies-and-more)
  - [playbooks/linux/ping\_hosts.yml](#playbookslinuxping_hostsyml)
  - [playbooks/linux/audit\_linux\_version.yml](#playbookslinuxaudit_linux_versionyml)
  - [playbooks/linux/audit\_firewall\_isolation.yml](#playbookslinuxaudit_firewall_isolationyml)
  - [playbooks/linux/audit\_dns\_and\_network.yml](#playbookslinuxaudit_dns_and_networkyml)
  - [playbooks/linux/configure\_apt\_cacher\_ng.yml](#playbookslinuxconfigure_apt_cacher_ngyml)
  - [playbooks/linux/update\_linux\_vms.yml](#playbookslinuxupdate_linux_vmsyml)
  - [playbooks/linux/check\_mount\_disks.yml](#playbookslinuxcheck_mount_disksyml)
  - [playbooks/disk\_azure/configure\_mysql\_mount\_disk.yml](#playbooksdisk_azureconfigure_mysql_mount_diskyml)
  - [playbooks/linux/check\_mysql\_8\_4\_available.yml](#playbookslinuxcheck_mysql_8_4_availableyml)
  - [playbooks/linux/deploy\_mysql\_8\_4\_for\_zabbix\_7.yml with roles mysql\_8\_4](#playbookslinuxdeploy_mysql_8_4_for_zabbix_7yml-with-roles-mysql_8_4)
  - [playbooks/linux/check\_mysql\_zabbix\_and\_admin\_auth.yml](#playbookslinuxcheck_mysql_zabbix_and_admin_authyml)
  - [playbooks/linux/zabbix\_7\_standalone\_guided\_setup/deploy\_zabbix\_server\_7\_no\_role.yml](#playbookslinuxzabbix_7_standalone_guided_setupdeploy_zabbix_server_7_no_roleyml)
  - [playbooks/linux/zabbix\_7\_standalone\_guided\_setup/deploy\_zabbix\_server\_proxy\_7\_no\_role.yml](#playbookslinuxzabbix_7_standalone_guided_setupdeploy_zabbix_server_proxy_7_no_roleyml)
  - [playbooks/linux/zabbix\_7\_standalone\_guided\_setup/deploy\_zabbix\_agent2\_to\_mysql\_8\_4.yml](#playbookslinuxzabbix_7_standalone_guided_setupdeploy_zabbix_agent2_to_mysql_8_4yml)
  - [Verify in zabbix management](#verify-in-zabbix-management)
  - [Encryption zabbix](#encryption-zabbix)
  - [playbooks/linux/configure\_zabbix\_agent2\_psk.yml](#playbookslinuxconfigure_zabbix_agent2_pskyml)
  - [Need to do config changes? Do a demo on it!](#need-to-do-config-changes-do-a-demo-on-it)
  - [Baseline done lessons learned](#baseline-done-lessons-learned)
- [Playbooks baseline extended](#playbooks-baseline-extended)
  - [Ansible vault and roles](#ansible-vault-and-roles)
    - [Standard 4-Step Rollout Gate for Every New Role](#standard-4-step-rollout-gate-for-every-new-role)
  - [playbooks/deploy\_zabbix\_server\_7.yml with roles zabbix\_server\_7 encrypt and decrypt](#playbooksdeploy_zabbix_server_7yml-with-roles-zabbix_server_7-encrypt-and-decrypt)
    - [Example encrypt and decrypt](#example-encrypt-and-decrypt)
    - [playbooks/deploy\_zabbix\_server\_7.yml with roles zabbix\_server\_7 TODO](#playbooksdeploy_zabbix_server_7yml-with-roles-zabbix_server_7-todo)
  - [playbooks/linux/configure\_https\_zabbix\_apache.yml TODO](#playbookslinuxconfigure_https_zabbix_apacheyml-todo)
  - [playbooks/ zabbix server proxy role TODO](#playbooks-zabbix-server-proxy-role-todo)
- [ansiblectr01\_setup windows](#ansiblectr01_setup-windows)
- [Playbooks windows](#playbooks-windows)
- [tree -I 'images'](#tree--i-images)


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


## When to start using Ansible or IaC ?

Start using Ansible as soon as you find yourself repeating the same server setup steps more than two or three times—or managing roughly 3–5+ machines—and you want reproducible, version-controlled changes without installing agents on target hosts.

Clear Signals It’s Time to Adopt Ansible:


> [!TIP]
> Scripts are getting brittle/increasingly fragile and difficult to maintain:

If your shell scripts are full of if/else checks to see whether a package is already installed or a line already exists in a config file, you are manually reinventing Ansible’s idempotency


> [!TIP]
> Onboarding or disaster recovery takes too long:

If rebuilding a crashed server or setting up a new developer's environment requires following a 20-step checklist in a wiki, turning that checklist into a playbook immediately pays for itself.


> [!TIP]
> You need an audit trail

When multiple people touch infrastructure, storing playbooks in Git tells you who changed a firewall rule or config file, when they did it, and why.


> [!TIP]
> Zero-footprint constraints

Ansible runs over standard SSH (or WinRM for Windows) using Python, it is ideal when you don't want the overhead or security surface of running a persistent background daemon on every target machine.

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

This is what we are doing in test to show the PPOC:

We add a controlnode vm (2 Cpu's, 6~8 GB Ram and 50GB OS disk) and that is where we do all the work from with Ansible IaC.

The rest stays the same.

![topology](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/topology5.png)

---

The better way to do this is:

An Ansible Control Node in Level 2.5 managing components in Level 2 is consistent with Purdue and ISA/IEC 62443 principles, provided the management path is explicitly authorized, encrypted, and limited to supported systems.


![topology best](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/topology_best.png)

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
| **FW-01b Optional** | `ansiblectr01` | Zone 2.5 (iDMZ) | `ppa.launchpadcontent.net` | External / Internet | TCP 80, 443     | Ansible PPA repository and Ansible Galaxy collection access        |
| **FW-01c** | `ansiblectr01` | Zone 2.5 (iDMZ) | `repo.zabbix.com`                                | External / Internet | TCP 80, 443     | Zabbix official repository and package updates                     |

The https://ppa.launchpadcontent.net/ansible/ansible/ubuntu/,  ppa.launchpadcontent.net should be enough.

[https://ppa.launchpadcontent.net/ansible/ansible/ubuntu/](https://ppa.launchpadcontent.net/ansible/ansible/ubuntu/) provides the community ansible package, which bundles ansible-core (including ansible.builtin) together with a large curated set of community collections (such as community.general, ansible.posix, community.docker, community.mysql, ansible.netcommon, etc.).

FW-01b Optional:

* The https://ppa.launchpadcontent.net/ansible/ansible/ubuntu/,  ppa.launchpadcontent.net should be enough.!
* [https://ppa.launchpadcontent.net/ansible/ansible/ubuntu/](https://ppa.launchpadcontent.net/ansible/ansible/ubuntu/) provides the community ansible package, which bundles ansible-core (including ansible.builtin) together with a large curated set of community collections (such as community.general, ansible.posix, community.docker, community.mysql, ansible.netcommon, etc.).

> [!NOTE]  
> Highlights information that users should take into account, even when skimming.
> If you do not need the latest Ansible version.
> Removed ppa.launchpadcontent.net: FW-01b is gone, and ansible / ansible-core installation uses the Ubuntu archive (FW-01a) instead.


## Firewall Rule Matrix (Purdue / ISA-95 Architecture)

| Rule ID    | Source Host           | Source Zone         | Destination FQDN / Host                          | Destination Zone    | Protocol / Port      | Purpose                                             |
| :--------- | :-------------------- | :------------------ | :----------------------------------------------- | :------------------ | :------------------- | :-------------------------------------------------- |
| **FW-01a** | `ansiblectr01`        | Zone 2.5 (iDMZ)     | `archive.ubuntu.com`, `security.ubuntu.com`      | External / Internet | TCP 80, 443          | Ubuntu OS repository update traffic                 |
| **FW-01b** | `ansiblectr01`        | Zone 2.5 (iDMZ)     | `repo.zabbix.com`                                | External / Internet | TCP 80, 443          | Zabbix APT repository & Agent2 `.msi` downloads     |
| (**FW-01c Optional**) | `ansiblectr01`        | Zone 2.5 (iDMZ)     | `ppa.launchpadcontent.net`            | External / Internet | TCP 80, 443          | Ansible PPA repository & Ansible Galaxy collections. Optional can use FW-01a  |
| **FW-02**  | `ansiblectr01`        | Zone 2.5 (iDMZ)     | `zabbix01`, `mysql01`                            | Zone 2.5 (iDMZ)     | TCP 22               | Ansible SSH configuration & management              |
| **FW-03**  | `ansiblectr01`        | Zone 2.5 (iDMZ)     | `zabbix02`                                       | Zone 2 (Control/OT) | TCP 22               | Ansible SSH configuration & management              |
| **FW-04**  | `ansiblectr01`        | Zone 2.5 (iDMZ)     | Windows VMs                                      | Zone 2 (Control/OT) | TCP 5985, 5986 or 22 | Ansible WinRM / SSH management                      |
| **FW-05**  | `zabbix01`, `mysql01` | Zone 2.5 (iDMZ)     | `ansiblectr01`                                   | Zone 2.5 (iDMZ)     | TCP 3142             | Internal APT package updates (`apt-cacher-ng`)      |
| **FW-06**  | `zabbix02`            | Zone 2 (Control/OT) | `ansiblectr01`                                   | Zone 2.5 (iDMZ)     | TCP 3142             | Internal APT package updates (`apt-cacher-ng`)      |
| **FW-07 Optional**  | Windows VMs           | Zone 2 (Control/OT) | `ansiblectr01`                                   | Zone 2.5 (iDMZ)     | TCP 80               | Apache HTTP download of `zabbix_agent2.msi`         |
| **FW-08**  | `zabbix01`            | Zone 2.5 (iDMZ)     | `mysql01`                                        | Zone 2.5 (iDMZ)     | TCP 3306             | MySQL database query traffic                        |
| **FW-09**  | `zabbix02`            | Zone 2 (Control/OT) | `zabbix01`                                       | Zone 2.5 (iDMZ)     | TCP 10051            | Active Proxy metric data push                       |
| **FW-10**  | Windows VMs           | Zone 2 (Control/OT) | `zabbix02`                                       | Zone 2 (Control/OT) | TCP 10051            | Zabbix Agent2 active metric submission              |
| **FW-11**  | Admin Workstations    | Level 3.5 (IT)      | `zabbix01`                                       | Zone 2.5 (iDMZ)     | TCP 80, 443, 3142    | Zabbix Web and Apt-cacher user interface access           |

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

* zabbix01, 10.68.68.5, (access via temporary socat from ansiblectr01 vias bash)
* mysql01, 10.68.68.6, no outbund internet by default
* zabbix02, 10.68.20.04, no outbund internet by default


# Ansible configuration POC


This is what we are building.

![topology](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/topology5.png)

## Create ansiblectr01 Subnet 1 (iDMZ / Management)

![ansible](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/ansiblectr01.png)

## ansiblectr01_setup linux

Go to ansiblectr01_setup\ansible_setup_linux.md

1. Install ansible
2. Set up ansible user
3. Set up apt-cacher-ng (apache for windows get *msi)
4. Run ping
5. Run playbook configure apt-cacher-ng


# Playbooks linux baseline and setup monitoring stack

Playbooks baseline and setup monitoring stack, init nodes and some extra templates that are useful.


## Executing playbooks



```bash
--syntax-check 

--check

--diff

--limit
```

Read more at below link before you start.

* https://docs.ansible.com/projects/ansible/latest/playbook_guide/playbooks_execution.html

> [!TIP]
> Optional information to help a user be more successful.


## Controlling playbook execution: strategies and more

https://docs.ansible.com/projects/ansible/latest/playbook_guide/playbooks_strategies.html#selecting-a-strategy

##  playbooks/linux/ping_hosts.yml

```bash
azureuser@ansiblectr01

cd ansible-io-ot-lab

--syntax-check 

--check

--diff

--limit

ansible-playbook -i inventory/hosts_azure.ini playbooks/linux/configure_apt_cacher_ng.yml


```

## playbooks/linux/audit_linux_version.yml


```bash
azureuser@ansiblectr01

cd ansible-io-ot-lab

--syntax-check 

--check

--diff

--limit

ansible-playbook -i inventory/hosts_azure.ini playbooks/linux/audit_linux_version.yml


```


## playbooks/linux/audit_firewall_isolation.yml


```bash
azureuser@ansiblectr01

cd ansible-io-ot-lab

--syntax-check 

--check

--diff

--limit

ansible-playbook -i inventory/hosts_azure.ini playbooks/linux/audit_firewall_isolation.yml


```

## playbooks/linux/audit_dns_and_network.yml


```bash
azureuser@ansiblectr01

cd ansible-io-ot-lab

--syntax-check 

--check

--diff

--limit

ansible-playbook -i inventory/hosts_azure.ini playbooks/linux/audit_dns_and_network.yml


```

##  playbooks/linux/configure_apt_cacher_ng.yml


```bash
azureuser@ansiblectr01

cd ansible-io-ot-lab

--syntax-check 

--check

--diff

--limit

ansible-playbook -i inventory/hosts_azure.ini playbooks/linux/configure_apt_cacher_ng.yml


```

## playbooks/linux/update_linux_vms.yml


```bash
azureuser@ansiblectr01

cd ansible-io-ot-lab

--syntax-check 

--check

--diff

--limit

ansible-playbook -i inventory/hosts_azure.ini playbooks/linux/update_linux_vms.yml


```

## playbooks/linux/check_mount_disks.yml


```bash
azureuser@ansiblectr01

cd ansible-io-ot-lab

--syntax-check 

--check

--diff

--limit

ansible-playbook -i inventory/hosts_azure.ini playbooks/linux/check_mount_disks.yml


```

## playbooks/disk_azure/configure_mysql_mount_disk.yml


```bash
azureuser@ansiblectr01

cd ansible-io-ot-lab

--syntax-check 

--check

--diff

--limit

ansible-playbook -i inventory/hosts_azure.ini playbooks/disk_azure/configure_mysql_mount_disk.yml


```

## playbooks/linux/check_mysql_8_4_available.yml


```bash
azureuser@ansiblectr01

cd ansible-io-ot-lab

--syntax-check 

--check

--diff

--limit

ansible-playbook -i inventory/hosts_azure.ini playbooks/linux/check_mysql_8_4_available.yml


```

## playbooks/linux/deploy_mysql_8_4_for_zabbix_7.yml with roles mysql_8_4

This uses a role

```yml

---
# Version: 1.0.0
# Description: Master playbook to deploy the MySQL role across database servers.

- name: Deploy Secure MySQL Database Server
  hosts: db_servers_mysql
  become: true
  # Note: This playbook deploys the MySQL role to all hosts in the db_servers_mysql group, ensuring that the MySQL database server is installed, secured, and configured properly.
  # It also creates a Zabbix database and user for monitoring purposes.
  roles:
    - mysql_8_4
```

Roles let you automatically load related vars, files, tasks, handlers, and other Ansible artifacts based on a known file structure. After you group your content into roles, you can easily reuse them and share them with other users.

We will look more at roles later when we do more ansible, if you wan to learn now:

* https://docs.ansible.com/projects/ansible/latest/playbook_guide/playbooks_reuse_roles.html


```bash
azureuser@ansiblectr01

cd ansible-io-ot-lab

--syntax-check 

--check

--diff

--limit

ansible-playbook -i inventory/hosts_azure.ini playbooks/linux/deploy_mysql_8_4_for_zabbix_7.yml


```

## playbooks/linux/check_mysql_zabbix_and_admin_auth.yml

This uses the role we created in the step above

```yml

---
# Version: 1.4.1
# Description: Login to MySQL as the Zabbix user and Admin user to verify that the users have been created and can access the database.
# aspen

- name: Login to MySQL as Zabbix user
  hosts: mysql01
  become: true
  # Here we are using vars_files to include the default variables from the mysql role, which contains the zabbix_password variable
  vars_files:
    - roles/mysql_8_4/defaults/main.yml
  tasks:
    # Verify Zabbix User Access
```


```bash
azureuser@ansiblectr01

cd ansible-io-ot-lab

--syntax-check 

--check

--diff

--limit

ansible-playbook -i inventory/hosts_azure.ini playbooks/linux/check_mysql_zabbix_and_admin_auth.yml


```


## playbooks/linux/zabbix_7_standalone_guided_setup/deploy_zabbix_server_7_no_role.yml

> [!NOTE]  
> Highlights information that users should take into account, even when skimming.
> You can run this playbook or Playbooks baseline extended for zabbix server where we use roles

```bash
azureuser@ansiblectr01

cd ansible-io-ot-lab

--syntax-check 

--check

--diff

--limit

--check --diff

ansible-playbook -i inventory/hosts_azure.ini playbooks/linux/zabbix_7_standalone_guided_setup/deploy_zabbix_server_7_no_role.yml


```


Use socat on ansiblectr01 (your jump/control host) and vist zabbix welcome

Socat must be started every time

> [!NOTE]  
> Highlights information that users should take into account, even when skimming.

Yes—running socat in your terminal like that is temporary. It stops as soon as you press Ctrl+C, close the SSH session, or reboot ansiblectr01, so you have to start it again whenever you want to check Zabbix via that relay.

Use socat on ansiblectr01 (your jump/control host) to forward a local port on ansiblectr01 to port 80 on zabbix01, then either browse http://<ansiblectr01-ip>:8080/zabbix directly or tunnel 8080 to your local machine over SSH.


Open NSG 8080 in Azure on ansiblectr01

```bash
bash socat/run_socat.sh

# stop it.

bash socat/pkill_socat.sh

```

Configure zabbix in the gui and voila!

![zabbix_up](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/zabbix_up.png)



## playbooks/linux/zabbix_7_standalone_guided_setup/deploy_zabbix_server_proxy_7_no_role.yml

> [!NOTE]  
> Highlights information that users should take into account, even when skimming.
> You can run this playbook or Playbooks baseline extended for zabbix server where we use roles

```bash
azureuser@ansiblectr01

cd ansible-io-ot-lab

--syntax-check 

--check

--diff

--limit

--check --diff

ansible-playbook -i inventory/hosts_azure.ini playbooks/linux/zabbix_7_standalone_guided_setup/deploy_zabbix_server_proxy_7_no_role.yml


```

Go to zabbix gui and configure the proxy.

Add a host with same name and use monitored by proxy and pick self

![proxy up](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/zabbix_proxy_up.png)

And add it to the front page.


![front page](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/front_page.png)

## playbooks/linux/zabbix_7_standalone_guided_setup/deploy_zabbix_agent2_to_mysql_8_4.yml

Deploy zabbix agent2 to mysql01, then only one we are missing.

```bash
azureuser@ansiblectr01

cd ansible-io-ot-lab

--syntax-check 

--check

--diff

--limit

--check --diff

ansible-playbook -i inventory/hosts_azure.ini playbooks/linux/zabbix_7_standalone_guided_setup/deploy_zabbix_agent2_to_mysql_8_4.yml


```

## Verify in zabbix management


![baseline up](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/baseline_up.png)


## Encryption zabbix

Zabbix supports encrypted communications between Zabbix server, Zabbix proxy, Zabbix agent, zabbix_sender and zabbix_get utilities using Transport Layer Security (TLS) protocol v.1.2. Encryption is supported starting with Zabbix 3.0. Certificate-based and pre-shared key-based encryption is supported.


* https://www.zabbix.com/documentation/4.2/en/manual/encryption

## playbooks/linux/configure_zabbix_agent2_psk.yml

PSK value is a hard to guess string of hexadecimal digits, for example, "e560cb0d918d26d31b4f642181f5f570ad89a390931102e5391d08327ba434e9".

* https://www.zabbix.com/documentation/4.2/en/manual/encryption/using_pre_shared_keys

```bash
azureuser@ansiblectr01

cd ansible-io-ot-lab

--syntax-check 

--check

--diff

--limit

--check --diff

ansible-playbook -i inventory/hosts_azure.ini playbooks/linux/zabbix_7_standalone_guided_setup/configure_zabbix_agent2_psk.yml


```


## Need to do config changes? Do a demo on it!

Just run the playbooks again with new changes, example:

deploy_zabbix_agent2_to_mysql_8_4.yml

From

```ini
zabbix_agent_log_file_size: "200"
```

To

```ini
zabbix_agent_log_file_size: "400"

```
On localhost

```bash
git add .
git commit -m "chg agent2"
git pull origin main

```
On ansiblectr01

```bash
cd ansible-io-ot-lab$

ansible-playbook -i inventory/hosts_azure.ini playbooks/linux/zabbix_7_standalone_guided_setup/deploy_zabbix_agent2_to_mysql_8_4.yml
```

And run the playbook again, since we are using notify and handlers.

Then only the config changes, nothing else, so then we have all the configuration saved.

Add a new field to change, well yes, go ahead, but run it in --diff or --check first

## Baseline done lessons learned

Now the baseline is done and we have our setup running.

The only thing to have in mind is that:

1. Doing a mount is tricky process with automation
2. It is easy by hand


Mounts are tricky to automate because hypervisors expose disks and block devices differently across platforms, device paths can shift on hot-plug or reboots, and mounting before a disk is formatted or before its parent storage/service unit is ready can fail or block boot. Manual setup avoids automation edge cases because you can inspect the exact block device, filesystem, and service state directly before committing anything permanent.


Why Automated Mounts Get Tricky Across Hypervisors

* Inconsistent hypervisor disk naming and bus types: Virtual disks can appear as /dev/vdX, /dev/sdX, /dev/nvmeXnY, or by-id/UUID paths depending on the hypervisor and driver stack, so hardcoded device names break across VMs or reboots.

* Unformatted or partially prepared disks: Automation can fail if a newly attached disk has no partition table or filesystem yet, or if a playbook assumes a filesystem already exists.

* Boot and service ordering dependencies: Adding a mount to /etc/fstab without proper options or ordering can stall boot if a device is delayed, while services that write to a mounted path (such as databases or log stores) can start before the mount is active unless service/mount dependencies are aligned.

* Idempotency and drift risks: Re-running naive mount or /etc/fstab tasks can duplicate entries, remount unexpectedly, or fail when a mount point already contains data.



Practical Rules for Keeping Mounts Reliable

* Mount by UUID or /dev/disk/by-id: Avoid raw /dev/sdX or /dev/vdX names in automation; resolve the target filesystem by UUID or persistent by-id path.

* Separate provisioning from mounting: Prepare/format new disks deliberately or guard mount tasks with explicit checks so automation never formats an active disk by mistake.

* Keep manual verification in the loop for storage changes: Attach and inspect new virtual disks by hand when building a baseline, then automate only well-tested, idempotent mount checks and service dependencies.

# Playbooks baseline extended

Here we start with extended playbooks and more.

So the focus here is to make reusalble modules or roles so any playbook can use vars and it also make the playbook smaller since we are chopping up the parts.

Have a look at what we did for installing mysql 8.4:

playbooks\linux\roles\mysql_8_4

* default
* handlers
* tasks
* templates
* vars


Secrets Management: Moving plaintext passwords out of defaults/main.yml into ansible-vault (which your playbook comments already note as the next step).

TLS & Web Hardening: Finishing configure_https_zabbix_apache.yml so Zabbix Web and Semaphore UI run behind proper HTTPS/TLS.

Cross-Platform Completion: Adding the Windows Server setup and WinRM/PSRP patching/agent playbooks so the OT zone demo covers both Linux and Windows end to end.



## Ansible vault and roles



Go to ansible_vault.

The main setup is:

Enterprise Role Layout With Vault in Git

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

### Standard 4-Step Rollout Gate for Every New Role

1. Scaffold and verify the Vault override first: Create defaults/main.yml, vars/main.yml (with safe placeholders), and tasks/main.yml (include_vars: file: vault.yml), create/encrypt vars/vault.yml on ansiblectr01, and run a quick check (such as ansible.builtin.assert on secret length or a temporary debug check) until it succeeds with failed=0.

2. Remove any plaintext secret output: Delete any temporary debug task that prints secret strings, and ensure no_log: true is set on tasks that consume vaulted passwords or keys.

3. Build out the real role tasks, templates, and handlers: Add your MySQL/Zabbix installation, configuration templates (*.j2), and handlers now that the vaulted variables are confirmed working.

4. Run --syntax-check and full execution: Execute ansible-playbook with --vault-password-file ~/.vault_pass.txt on ansiblectr01 and verify idempotency across a second run.



## playbooks/deploy_zabbix_server_7.yml with roles zabbix_server_7 encrypt and decrypt 

Here we start with extended playbooks, roles and vault.


### Example encrypt and decrypt
Asumming you have set up:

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

If you did not do that go to ansible_vault and have not set up vault, do that before you continue.

```bash
azureuser@ansiblectr01

cd ansible-io-ot-lab

--syntax-check 

--check

--diff

--limit


# This file we must create on the ansible host
nano playbooks/linux/roles/zabbix_server_7/vars/vault.yml


```
Add:

```yml
---
# Version: 1.0.0
# Description: Role variable placeholders overridden by encrypted vars/vault.yml on ansiblectr01.
# On your ansible controll node you make
# nano playbooks/linux/roles/zabbix_server_7/vars/vault.yml
# Test the play and after succes, encypt it:
# cd ~/ansible-io-ot-lab
# ansible-vault encrypt --vault-password-file ~/.vault_pass.txt playbooks/linux/roles/zabbix_server_7/vars/vault.yml
# Edit it:
# cd ~/ansible-io-ot-lab
# EDITOR=nano ansible-vault edit --vault-password-file ~/.vault_pass.txt playbooks/linux/roles/zabbix_server_7/vars/vault.yml
zabbix_db_password: "change-me-example-value!"
```

Check it

```bash

--syntax-check 

--check

--diff

--limit


ansible-playbook -i inventory/hosts_azure.ini playbooks/linux/deploy_zabbix_server_7.yml --syntax-check

ansible-playbook -i inventory/hosts_azure.ini playbooks/linux/deploy_zabbix_server_7.yml
```

Result before encrypt

```log

PLAY [Deploy zabbix server on a target host using a role and vault] ****************************************************

TASK [Gathering Facts] *************************************************************************************************
Tuesday 08 December 2026  21:50:35 +0000 (0:00:00.013)       0:00:00.013 ******
ok: [zabbix01]

TASK [zabbix_server_7 : Load encrypted vault variables] ****************************************************************
Tuesday 08 December 2026  21:50:37 +0000 (0:00:01.987)       0:00:02.000 ******
ok: [zabbix01]

TASK [zabbix_server_7 : Verify vaulted Zabbix database password is loaded] *********************************************
Tuesday 08 December 2026  21:50:37 +0000 (0:00:00.033)       0:00:02.034 ******
ok: [zabbix01] => {
    "changed": false,
    "msg": "Vault secret zabbix_password loaded successfully (length: 24), change-me-example-value!"
}

PLAY RECAP *************************************************************************************************************
zabbix01                   : ok=3    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0


TASKS RECAP ************************************************************************************************************
Tuesday 08 December 2026  21:50:37 +0000 (0:00:00.096)       0:00:02.131 ******
===============================================================================
Gathering Facts ------------------------------------------------------------------------------------------------- 1.99s
zabbix_server_7 : Verify vaulted Zabbix database password is loaded --------------------------------------------- 0.10s
zabbix_server_7 : Load encrypted vault variables ---------------------------------------------------------------- 0.03s

PLAYBOOK RECAP *********************************************************************************************************
Playbook run took 0 days, 0 hours, 0 minutes, 2 seconds
```

Encrypt it:


```bash
cd ~/ansible-io-ot-lab
ansible-vault encrypt --vault-password-file ~/.vault_pass.txt playbooks/linux/roles/zabbix_server_7/vars/vault.yml

cat playbooks/linux/roles/zabbix_server_7/vars/vault.yml
```

![vault](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/vault.png)


Example vault toplogy for roles zabbix_server_7:

![vault top](https://github.com/spawnmarvel/ansible-io-ot-lab/blob/main/docs/images/vault_top.png)

Run it

```bash

cd ~/ansible-io-ot-lab

# Now you muust use vault file created earlier

--syntax-check 

--check

--diff

--limit

EDITOR=nano ansible-vault encrypt --vault-password-file ~/.vault_pass.txt playbooks/linux/roles/zabbix_server_7/vars/vault.yml

EDITOR=nano ansible-vault edit --vault-password-file ~/.vault_pass.txt playbooks/linux/roles/zabbix_server_7/vars/vault.yml

ansible-playbook -i inventory/hosts_azure.ini playbooks/linux/deploy_zabbix_server_7.yml --vault-password-file ~/.vault_pass.txt --syntax-check

ansible-playbook -i inventory/hosts_azure.ini playbooks/linux/deploy_zabbix_server_7.yml --vault-password-file ~/.vault_pass.txt

```

Result

```console
PLAY [Deploy zabbix server on a target host using a role and vault] ****************************************************

TASK [Gathering Facts] *************************************************************************************************
Tuesday 08 December 2026  21:57:41 +0000 (0:00:00.013)       0:00:00.013 ******
ok: [zabbix01]

TASK [zabbix_server_7 : Load encrypted vault variables] ****************************************************************
Tuesday 08 December 2026  21:57:43 +0000 (0:00:01.968)       0:00:01.982 ******
ok: [zabbix01]

TASK [zabbix_server_7 : Verify vaulted Zabbix database password is loaded] *********************************************
Tuesday 08 December 2026  21:57:43 +0000 (0:00:00.049)       0:00:02.031 ******
ok: [zabbix01] => {
    "changed": false,
    "msg": "Vault secret zabbix_password loaded successfully (length: 24), change-me-example-value!"
}

PLAY RECAP *************************************************************************************************************
zabbix01                   : ok=3    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0


TASKS RECAP ************************************************************************************************************
Tuesday 08 December 2026  21:57:44 +0000 (0:00:00.089)       0:00:02.121 ******
===============================================================================
Gathering Facts ------------------------------------------------------------------------------------------------- 1.97s
zabbix_server_7 : Verify vaulted Zabbix database password is loaded --------------------------------------------- 0.09s
zabbix_server_7 : Load encrypted vault variables ---------------------------------------------------------------- 0.05s

PLAYBOOK RECAP *********************************************************************************************************
```

To edit the encrypted file, i.e you want to change or add some vars.


```bash

cd ~/ansible-io-ot-lab
EDITOR=nano ansible-vault edit --vault-password-file ~/.vault_pass.txt playbooks/linux/roles/zabbix_server_7/vars/vault.yml

# edit the password
```

Run it again

```bash

cd ~/ansible-io-ot-lab

--syntax-check 

--check

--diff

--limit

--check --diff

# Now you must use vault file created earlier or ask for pass

# 1. Non-interactive run using your password file (standard automated/CLI run)
ansible-playbook -i inventory/hosts_azure.ini playbooks/linux/deploy_zabbix_server_7.yml --vault-password-file ~/.vault_pass.txt

# 2. Interactive password prompt instead of ~/.vault_pass.txt
ansible-playbook -i inventory/hosts_azure.ini playbooks/linux/deploy_zabbix_server_7.yml --ask-vault-pass

# 3. Syntax check before running
ansible-playbook -i inventory/hosts_azure.ini playbooks/linux/deploy_zabbix_server_7.yml --vault-password-file ~/.vault_pass.txt --syntax-check

# 4. Dry run with diffs on a single host
ansible-playbook -i inventory/hosts_azure.ini playbooks/linux/deploy_zabbix_server_7.yml --vault-password-file ~/.vault_pass.txt --check --diff --limit zabbix01

```

Result

```console
[...]
TASK [zabbix_server_7 : Verify vaulted Zabbix database password is loaded] *********************************************
Tuesday 08 December 2026  22:00:27 +0000 (0:00:00.048)       0:00:02.003 ******
ok: [zabbix01] => {
    "changed": false,
    "msg": "Vault secret zabbix_password loaded successfully (length: 35), change-me-example-value!-08.12.2026"
}

PLAY RECAP *************************************************************************************************************
zabbix01                   : ok=3    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
[...]

```

### playbooks/deploy_zabbix_server_7.yml with roles zabbix_server_7 TODO

Here is the finishied playbook for deploying zabbix server 7, zabbix agent2 using roles.

Either you ran the zabbix_7_standalone_guided_setup or you can run this.

```bash

--syntax-check 

--check

--diff

--limit

--vault-password-file ~/.vault_pass.txt

--check --diff

ansible-playbook -i inventory/hosts_azure.ini playbooks/linux/deploy_zabbix_server_7.yml --vault-password-file ~/.vault_pass.txt --syntax-check

ansible-playbook -i inventory/hosts_azure.ini playbooks/linux/deploy_zabbix_server_7.yml --check --diff --vault-password-file ~/.vault_pass.txt

ansible-playbook -i inventory/hosts_azure.ini playbooks/linux/deploy_zabbix_server_7.yml --vault-password-file ~/.vault_pass.txt

```


## playbooks/linux/configure_https_zabbix_apache.yml TODO


But lets secure apache2 before we start with roles.

```bash
azureuser@ansiblectr01

cd ansible-io-ot-lab

--syntax-check 

--check

--diff

--limit

--vault-password-file ~/.vault_pass.txt

--check --diff

ansible-playbook -i inventory/hosts_azure.ini 


```

## playbooks/ zabbix server proxy role TODO

Here we start with extended playbooks and more roles.

Either you ran the zabbix_7_standalone_guided_setup or you can run this

```bash
azureuser@ansiblectr01

cd ansible-io-ot-lab

--syntax-check 

--check

--diff

--limit

--vault-password-file ~/.vault_pass.txt

--check --diff

ansible-playbook -i inventory/hosts_azure.ini 


```

# ansiblectr01_setup windows

Go to ansible_windows

# Playbooks windows

Go to ansible_windows

# tree -I 'images'

```bash
azureuser@ansiblectr01:~/ansible-io-ot-lab$ tree -I 'images'
.
├── ansible.cfg
├── ansible_vault
│   └── readme.md
├── ansible_windows
│   ├── azure_iac_bicep
│   │   ├── bicep
│   │   │   ├── win_vm.bicep
│   │   │   └── win_vm.json
│   │   ├── params
│   │   │   └── win01.bicepparam
│   │   └── scripts
│   │       ├── teardown.sh
│   │       ├── win_check_what_if.sh
│   │       └── win_deploy.sh
│   └── readme.md
├── ansiblectr01_setup
│   ├── ansible_setup_linux.md
│   └── create_ansibleman.sh
├── azure_iac_bicep
│   ├── bicep
│   │   └── vm.bicep
│   ├── params
│   │   ├── mysql01.bicepparam
│   │   ├── zabbix01.bicepparam
│   │   └── zabbix02.bicepparam
│   ├── readme.md
│   └── scripts
│       ├── check_what_if.sh
│       ├── deploy.sh
│       ├── get_info_vms.sh
│       ├── get_info_vms_disk_and_nsg.sh
│       └── teardown.sh
├── bg
│   └── readme.md
├── crash_course_ansible
│   ├── Ansible Notes - Easy Explanation.pdf
│   ├── ansible_cheat_sheet.pdf
│   └── ansible_quickguide.md
├── docs
├── inventory
│   ├── hosts_azure.ini
│   └── hosts_windows.ini
├── playbooks
│   ├── disk_azure
│   │   └── configure_mysql_mount_disk.yml
│   ├── disk_vmware
│   │   └── configure_mysql_mount_disk.yml
│   ├── docs
│   │   └── a_playbook_quickguide.yml
│   ├── linux
│   │   ├── audit_dns_and_network.yml
│   │   ├── audit_firewall_isolation.yml
│   │   ├── audit_linux_version.yml
│   │   ├── check_mount_disks.yml
│   │   ├── check_mysql_8_4_available.yml
│   │   ├── check_mysql_zabbix_and_admin_auth.yml
│   │   ├── configure_apt_cacher_ng.yml
│   │   ├── deploy_mysql_8_4_for_zabbix_7.yml
│   │   ├── deploy_zabbix_server_7.yml
│   │   ├── fix_mysql_permission.yml
│   │   ├── ping_hosts.yml
│   │   ├── roles
│   │   │   ├── mysql_8_4
│   │   │   │   ├── defaults
│   │   │   │   │   └── main.yml
│   │   │   │   ├── handlers
│   │   │   │   │   └── main.yml
│   │   │   │   ├── tasks
│   │   │   │   │   └── main.yml
│   │   │   │   └── templates
│   │   │   │       └── override.cnf.j2
│   │   │   ├── zabbix_server_7
│   │   │   │   ├── defaults
│   │   │   │   │   └── main.yml
│   │   │   │   ├── handlers
│   │   │   │   │   └── main.yml
│   │   │   │   ├── tasks
│   │   │   │   │   └── main.yml
│   │   │   │   ├── templates
│   │   │   │   │   └── override.cnf.j2
│   │   │   │   └── vars
│   │   │   │       ├── main.yml
│   │   │   │       └── vault.yml
│   │   │   ├── zabbix_server_7_proxy
│   │   │   │   └── defaults
│   │   │   │       └── main.yml
│   │   │   ├── zabbix_server_8
│   │   │   │   └── defaults
│   │   │   │       └── main.yml
│   │   │   └── zabbix_server_8_proxy
│   │   │       └── defaults
│   │   │           └── main.yml
│   │   ├── update_linux_vms.yml
│   │   └── zabbix_7_standalone_guided_setup
│   │       ├── deploy_zabbix_agent2_to_mysql_8_4.yml
│   │       ├── deploy_zabbix_server_7_no_role.yml
│   │       └── deploy_zabbix_server_proxy_7_no_role.yml
│   ├── test
│   │   ├── audit_linux_version.yml
│   │   ├── configure_https_zabbix_apache.yml
│   │   ├── deploy_zabbix_agent_windows.yml
│   │   ├── roles
│   │   │   └── vault_test
│   │   │       ├── defaults
│   │   │       │   └── main.yml
│   │   │       ├── tasks
│   │   │       │   └── main.yml
│   │   │       └── vars
│   │   │           ├── main.yml
│   │   │           └── vault.yml
│   │   ├── test_and_check_mysql_permission.yml
│   │   └── test_vault_option2.yml
│   └── windows
│       ├── audit_kb_cve_2026_142748.yml
│       ├── ping_hosts.yml
│       └── roles
│           └── zabbix_agents_win
│               ├── defaults
│               │   └── main.yml
│               ├── handlers
│               │   └── main.yml
│               └── tasks
│                   └── main.yml
├── readme.md
├── readme_old.md
├── roles
├── socat
│   ├── pkill_socat.sh
│   └── run_socat.sh
├── test
│   └── roles
│       └── vault_test
│           └── vars
│               └── vault.yml
└── todo.txt

58 directories, 78 files
```