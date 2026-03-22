// ──────────────────────────────────────────────────────────────
// hub-spoke.bicep
// Deploys a hub-and-spoke VNet topology with peering
// ──────────────────────────────────────────────────────────────

@description('Azure region for all resources')
param location string = resourceGroup().location

@description('Prefix for all resource names')
param prefix string = 'az700'

@description('Tags to apply to all resources')
param tags object = {
  environment: 'lab'
  exam: 'AZ-700'
  managedBy: 'bicep'
}

// ──────────────────────────────────────────────────────────────
// Hub VNet
// ──────────────────────────────────────────────────────────────
resource hubVnet 'Microsoft.Network/virtualNetworks@2023-05-01' = {
  name: '${prefix}-hub-vnet'
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: ['10.0.0.0/16']
    }
    subnets: [
      {
        name: 'GatewaySubnet'
        properties: {
          addressPrefix: '10.0.0.0/27'
        }
      }
      {
        name: 'AzureFirewallSubnet'
        properties: {
          addressPrefix: '10.0.2.0/26'
        }
      }
      {
        name: 'HubSubnet'
        properties: {
          addressPrefix: '10.0.1.0/24'
        }
      }
    ]
  }
}

// ──────────────────────────────────────────────────────────────
// Spoke 1 VNet
// ──────────────────────────────────────────────────────────────
resource spoke1Vnet 'Microsoft.Network/virtualNetworks@2023-05-01' = {
  name: '${prefix}-spoke1-vnet'
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: ['10.1.0.0/16']
    }
    subnets: [
      {
        name: 'Spoke1Subnet'
        properties: {
          addressPrefix: '10.1.1.0/24'
        }
      }
    ]
  }
}

// ──────────────────────────────────────────────────────────────
// Spoke 2 VNet
// ──────────────────────────────────────────────────────────────
resource spoke2Vnet 'Microsoft.Network/virtualNetworks@2023-05-01' = {
  name: '${prefix}-spoke2-vnet'
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: ['10.2.0.0/16']
    }
    subnets: [
      {
        name: 'Spoke2Subnet'
        properties: {
          addressPrefix: '10.2.1.0/24'
        }
      }
    ]
  }
}

// ──────────────────────────────────────────────────────────────
// Peerings: Hub ↔ Spoke1
// ──────────────────────────────────────────────────────────────
resource hubToSpoke1 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2023-05-01' = {
  parent: hubVnet
  name: 'hub-to-spoke1'
  properties: {
    remoteVirtualNetwork: {
      id: spoke1Vnet.id
    }
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: true
    allowGatewayTransit: true
    useRemoteGateways: false
  }
}

resource spoke1ToHub 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2023-05-01' = {
  parent: spoke1Vnet
  name: 'spoke1-to-hub'
  properties: {
    remoteVirtualNetwork: {
      id: hubVnet.id
    }
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: true
    allowGatewayTransit: false
    useRemoteGateways: false
  }
  dependsOn: [hubToSpoke1]  // Peerings must be created sequentially
}

// ──────────────────────────────────────────────────────────────
// Peerings: Hub ↔ Spoke2
// ──────────────────────────────────────────────────────────────
resource hubToSpoke2 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2023-05-01' = {
  parent: hubVnet
  name: 'hub-to-spoke2'
  properties: {
    remoteVirtualNetwork: {
      id: spoke2Vnet.id
    }
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: true
    allowGatewayTransit: true
    useRemoteGateways: false
  }
  dependsOn: [spoke1ToHub]
}

resource spoke2ToHub 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2023-05-01' = {
  parent: spoke2Vnet
  name: 'spoke2-to-hub'
  properties: {
    remoteVirtualNetwork: {
      id: hubVnet.id
    }
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: true
    allowGatewayTransit: false
    useRemoteGateways: false
  }
  dependsOn: [hubToSpoke2]
}

// ──────────────────────────────────────────────────────────────
// Outputs
// ──────────────────────────────────────────────────────────────
output hubVnetId string = hubVnet.id
output spoke1VnetId string = spoke1Vnet.id
output spoke2VnetId string = spoke2Vnet.id
output hubSubnetIds object = {
  GatewaySubnet: resourceId('Microsoft.Network/virtualNetworks/subnets', hubVnet.name, 'GatewaySubnet')
  AzureFirewallSubnet: resourceId('Microsoft.Network/virtualNetworks/subnets', hubVnet.name, 'AzureFirewallSubnet')
  HubSubnet: resourceId('Microsoft.Network/virtualNetworks/subnets', hubVnet.name, 'HubSubnet')
}
