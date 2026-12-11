// Version: 1.2.0
// Description: Deploys a plain Windows Server VM, NIC with static private IP, and NSG (optional TCP 3389 rule) with no data disk.

@description('Name of the Windows virtual machine.')
param vmName string

@description('Azure region for all resources in this Resource Group.')
param location string = 'swedencentral'

@description('Azure VM SKU size.')
param vmSize string = 'Standard_D2as_v6'

@description('Local Windows administrator username (do not use azureuser or admin).')
param adminUsername string = 'winadmin'

@secure()
@description('Local Windows administrator password.')
param adminPassword string

@description('Full Resource ID of the target subnet in the existing VNet.')
param subnetId string

@description('Static private IPv4 address assigned to the VM NIC.')
param privateIpAddress string

@description('Optional source IP or CIDR allowed to connect via RDP (TCP 3389). Leave empty to add no RDP rule.')
param rdpSourceAddressPrefix string = ''

@description('Windows Server image SKU.')
param windowsImageSku string = '2025-datacenter-azure-edition'

@description('Storage SKU for the OS managed disk.')
param diskStorageType string = 'StandardSSD_LRS'

var nsgName = '${vmName}-nsg'
var nicName = '${vmName}-nic'
var osDiskName = '${vmName}_OsDisk_1'
var rdpRule = !empty(rdpSourceAddressPrefix)
  ? [
      {
        name: 'Allow-RDP'
        properties: {
          priority: 1000
          protocol: 'Tcp'
          access: 'Allow'
          direction: 'Inbound'
          sourceAddressPrefix: rdpSourceAddressPrefix
          sourcePortRange: '*'
          destinationAddressPrefix: privateIpAddress
          destinationPortRange: '3389'
        }
      }
    ]
  : []

resource nsg 'Microsoft.Network/networkSecurityGroups@2024-05-01' = {
  name: nsgName
  location: location
  properties: {
    securityRules: rdpRule
  }
}

resource nic 'Microsoft.Network/networkInterfaces@2024-05-01' = {
  name: nicName
  location: location
  properties: {
    enableAcceleratedNetworking: false
    networkSecurityGroup: {
      id: nsg.id
    }
    ipConfigurations: [
      {
        name: 'ipconfig1'
        properties: {
          privateIPAllocationMethod: 'Static'
          privateIPAddress: privateIpAddress
          subnet: {
            id: subnetId
          }
        }
      }
    ]
  }
}

resource vm 'Microsoft.Compute/virtualMachines@2024-07-01' = {
  name: vmName
  location: location
  properties: {
    hardwareProfile: {
      vmSize: vmSize
    }
    osProfile: {
      computerName: vmName
      adminUsername: adminUsername
      adminPassword: adminPassword
      windowsConfiguration: {
        enableAutomaticUpdates: true
        provisionVMAgent: true
      }
    }
    storageProfile: {
      imageReference: {
        publisher: 'MicrosoftWindowsServer'
        offer: 'WindowsServer'
        sku: windowsImageSku
        version: 'latest'
      }
      osDisk: {
        name: osDiskName
        createOption: 'FromImage'
        caching: 'ReadWrite'
        diskSizeGB: 127
        managedDisk: {
          storageAccountType: diskStorageType
        }
        deleteOption: 'Delete'
      }
    }
    networkProfile: {
      networkInterfaces: [
        {
          id: nic.id
          properties: {
            deleteOption: 'Delete'
          }
        }
      ]
    }
    securityProfile: {
      securityType: 'TrustedLaunch'
      uefiSettings: {
        secureBootEnabled: true
        vTpmEnabled: true
      }
    }
  }
}

output vmId string = vm.id
output privateIp string = nic.properties.ipConfigurations[0].properties.privateIPAddress
