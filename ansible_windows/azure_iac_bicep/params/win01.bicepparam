using '../bicep/win_vm.bicep'

param vmName = 'aveva01'
param location = 'swedencentral'
param vmSize = 'Standard_D2as_v6'
param adminUsername = 'winadmin'
param adminPassword = readEnvironmentVariable('WIN_ADMIN_PASSWORD')
param subnetId = '/subscriptions/<sub-id>/resourceGroups/<vnet-rg-name>/providers/Microsoft.Network/virtualNetworks/vnet_swc_01/subnets/OT'
param privateIpAddress = '10.68.20.5'
param windowsImageSku = '2025-datacenter-azure-edition'
param diskStorageType = 'StandardSSD_LRS'
