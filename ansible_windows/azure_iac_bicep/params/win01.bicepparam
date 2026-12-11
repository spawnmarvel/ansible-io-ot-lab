// Version: 1.0.0
// Description: Bicep parameters for win01 with static IP 10.68.20.5 on OT subnet and no data disk.

using '../bicep/win_vm.bicep'

var subId = readEnvironmentVariable('SUB_ID', '00000000-0000-0000-0000-000000000000')

param vmName = 'aveva01'
param location = 'swedencentral'
param vmSize = 'Standard_D2as_v6'
param adminUsername = 'winadmin'
param adminPassword = readEnvironmentVariable('WIN_ADMIN_PASSWORD', '')
param subnetId = '/subscriptions/${subId}/resourceGroups/NetworkWatcherRG/providers/Microsoft.Network/virtualNetworks/vnet_swc_01/subnets/OT'
param privateIpAddress = '10.68.20.5'
param windowsImageSku = '2025-datacenter-azure-edition'
param diskStorageType = 'StandardSSD_LRS'
