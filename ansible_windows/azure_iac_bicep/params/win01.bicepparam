// Version: 1.1.0
// Description: Bicep parameters for win01 on OT subnet (10.68.20.5), static Public IP, 01:00 shutdown, no data disk.

using '../bicep/win_vm.bicep'

var subId = readEnvironmentVariable('SUB_ID', '00000000-0000-0000-0000-000000000000')

param vmName = 'aveva01'
param location = 'swedencentral'
param vmSize = 'Standard_D2as_v6'
param adminUsername = 'winadmin'
param adminPassword = readEnvironmentVariable('WIN_ADMIN_PASSWORD', '')
param subnetId = '/subscriptions/${subId}/resourceGroups/NetworkWatcherRG/providers/Microsoft.Network/virtualNetworks/vnet_swc_01/subnets/OT'
param privateIpAddress = '10.68.20.5'
param autoShutdownTime = '0100'
param autoShutdownTimeZone = 'W. Europe Standard Time'
param windowsImageSku = '2025-datacenter-azure-edition'
param diskStorageType = 'StandardSSD_LRS'
