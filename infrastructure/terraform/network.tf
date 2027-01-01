# Dedicated VNet for VerdictAI private connectivity
resource "azurerm_virtual_network" "private" {
  name                = var.private_vnet_name
  location            = var.location
  resource_group_name = data.azurerm_resource_group.verdictai.name
  address_space       = var.private_vnet_address_space

  tags = {
    environment = "dev"
    project     = "VerdictAI"
  }
}

# Dedicated subnet for Azure Private Endpoints
resource "azurerm_subnet" "private_endpoints" {
  name                 = var.private_endpoint_subnet_name
  resource_group_name  = data.azurerm_resource_group.verdictai.name
  virtual_network_name = azurerm_virtual_network.private.name
  address_prefixes     = [var.private_endpoint_subnet_prefix]
}

# Reference the existing AKS-managed VNet
data "azurerm_virtual_network" "aks" {
  name                = var.aks_vnet_name
  resource_group_name = azurerm_kubernetes_cluster.verdictai.node_resource_group
}

# Connect VerdictAI private VNet to the existing AKS VNet
resource "azurerm_virtual_network_peering" "private_to_aks" {
  name                      = "peer-private-to-aks"
  resource_group_name       = azurerm_virtual_network.private.resource_group_name
  virtual_network_name      = azurerm_virtual_network.private.name
  remote_virtual_network_id = data.azurerm_virtual_network.aks.id

  allow_virtual_network_access = true
}

# Connect AKS VNet back to VerdictAI private VNet
resource "azurerm_virtual_network_peering" "aks_to_private" {
  name                      = "peer-aks-to-private"
  resource_group_name       = data.azurerm_virtual_network.aks.resource_group_name
  virtual_network_name      = data.azurerm_virtual_network.aks.name
  remote_virtual_network_id = azurerm_virtual_network.private.id

  allow_virtual_network_access = true
}

# Private DNS zone for PostgreSQL Private Link
resource "azurerm_private_dns_zone" "postgres" {
  name                = "privatelink.postgres.database.azure.com"
  resource_group_name = data.azurerm_resource_group.verdictai.name
}

# Link private DNS to the AKS-connected private VNet
resource "azurerm_private_dns_zone_virtual_network_link" "postgres" {
  name                  = "postgres-private-dns-link"
  resource_group_name   = data.azurerm_resource_group.verdictai.name
  private_dns_zone_name = azurerm_private_dns_zone.postgres.name
  virtual_network_id    = azurerm_virtual_network.private.id
  registration_enabled  = false
}

# Allow AKS VNet to resolve PostgreSQL private DNS records
resource "azurerm_private_dns_zone_virtual_network_link" "postgres_aks" {
  name                  = "postgres-aks-dns-link"
  resource_group_name   = data.azurerm_resource_group.verdictai.name
  private_dns_zone_name = azurerm_private_dns_zone.postgres.name
  virtual_network_id    = data.azurerm_virtual_network.aks.id
  registration_enabled  = false
}