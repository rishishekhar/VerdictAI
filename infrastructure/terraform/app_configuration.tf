locals {
  # Stable suffix keeps globally unique Azure names consistent with the GitOps endpoint.
  resource_name_suffix   = substr(sha1("rishishekhar/VerdictAI"), 0, 8)
  app_configuration_name = "appcs-verdictai-dev-${local.resource_name_suffix}"
  key_vault_name         = "kvverdictaidev${local.resource_name_suffix}"
}

resource "azurerm_app_configuration" "verdictai" {
  name                = local.app_configuration_name
  resource_group_name = data.azurerm_resource_group.verdictai.name
  location            = data.azurerm_resource_group.verdictai.location
  sku                 = "standard"

  local_auth_enabled         = false
  public_network_access      = "Disabled"
  purge_protection_enabled   = true
  soft_delete_retention_days = 7

  tags = {
    environment = "dev"
    project     = "VerdictAI"
  }
}

resource "azurerm_key_vault" "verdictai" {
  name                = local.key_vault_name
  location            = data.azurerm_resource_group.verdictai.location
  resource_group_name = data.azurerm_resource_group.verdictai.name
  tenant_id           = data.azurerm_client_config.current.tenant_id
  sku_name            = "standard"

  rbac_authorization_enabled    = true
  public_network_access_enabled = false
  purge_protection_enabled      = true
  soft_delete_retention_days    = 7

  tags = {
    environment = "dev"
    project     = "VerdictAI"
  }
}

resource "azurerm_private_dns_zone" "app_configuration" {
  name                = "privatelink.azconfig.io"
  resource_group_name = data.azurerm_resource_group.verdictai.name
}

resource "azurerm_private_dns_zone" "key_vault" {
  name                = "privatelink.vaultcore.azure.net"
  resource_group_name = data.azurerm_resource_group.verdictai.name
}

resource "azurerm_private_dns_zone_virtual_network_link" "app_configuration_private" {
  name                  = "appconfig-private-dns-link"
  resource_group_name   = data.azurerm_resource_group.verdictai.name
  private_dns_zone_name = azurerm_private_dns_zone.app_configuration.name
  virtual_network_id    = azurerm_virtual_network.private.id
  registration_enabled  = false
}

resource "azurerm_private_dns_zone_virtual_network_link" "app_configuration_aks" {
  name                  = "appconfig-aks-dns-link"
  resource_group_name   = data.azurerm_resource_group.verdictai.name
  private_dns_zone_name = azurerm_private_dns_zone.app_configuration.name
  virtual_network_id    = data.azurerm_virtual_network.aks.id
  registration_enabled  = false
}

resource "azurerm_private_dns_zone_virtual_network_link" "key_vault_private" {
  name                  = "keyvault-private-dns-link"
  resource_group_name   = data.azurerm_resource_group.verdictai.name
  private_dns_zone_name = azurerm_private_dns_zone.key_vault.name
  virtual_network_id    = azurerm_virtual_network.private.id
  registration_enabled  = false
}

resource "azurerm_private_dns_zone_virtual_network_link" "key_vault_aks" {
  name                  = "keyvault-aks-dns-link"
  resource_group_name   = data.azurerm_resource_group.verdictai.name
  private_dns_zone_name = azurerm_private_dns_zone.key_vault.name
  virtual_network_id    = data.azurerm_virtual_network.aks.id
  registration_enabled  = false
}

resource "azurerm_private_endpoint" "app_configuration" {
  name                = "pe-verdictai-appconfig-dev"
  location            = azurerm_virtual_network.private.location
  resource_group_name = data.azurerm_resource_group.verdictai.name
  subnet_id           = azurerm_subnet.private_endpoints.id

  private_service_connection {
    name                           = "psc-verdictai-appconfig"
    private_connection_resource_id = azurerm_app_configuration.verdictai.id
    subresource_names              = ["configurationStores"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = "appconfig-dns-zone-group"
    private_dns_zone_ids = [azurerm_private_dns_zone.app_configuration.id]
  }

  tags = {
    environment = "dev"
    project     = "VerdictAI"
  }
}

resource "azurerm_private_endpoint" "key_vault" {
  name                = "pe-verdictai-keyvault-dev"
  location            = azurerm_virtual_network.private.location
  resource_group_name = data.azurerm_resource_group.verdictai.name
  subnet_id           = azurerm_subnet.private_endpoints.id

  private_service_connection {
    name                           = "psc-verdictai-keyvault"
    private_connection_resource_id = azurerm_key_vault.verdictai.id
    subresource_names              = ["vault"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = "keyvault-dns-zone-group"
    private_dns_zone_ids = [azurerm_private_dns_zone.key_vault.id]
  }

  tags = {
    environment = "dev"
    project     = "VerdictAI"
  }
}

resource "azurerm_role_assignment" "app_configuration_data_reader" {
  scope                = azurerm_app_configuration.verdictai.id
  role_definition_name = "App Configuration Data Reader"
  principal_id         = azurerm_user_assigned_identity.verdictai_config_provider.principal_id
  principal_type       = "ServicePrincipal"
}

resource "azurerm_role_assignment" "key_vault_secrets_user" {
  scope                = azurerm_key_vault.verdictai.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_user_assigned_identity.verdictai_config_provider.principal_id
  principal_type       = "ServicePrincipal"
}

resource "azurerm_kubernetes_cluster_extension" "app_configuration_provider" {
  name           = "appconfigurationkubernetesprovider"
  cluster_id     = azurerm_kubernetes_cluster.verdictai.id
  extension_type = "Microsoft.AppConfiguration"

  release_namespace = "azappconfig-system"

  configuration_settings = {
    "global.clusterType" = "managedclusters"
  }
}

output "verdictai_app_configuration_endpoint" {
  description = "Nonsecret endpoint of the VerdictAI App Configuration store"
  value       = azurerm_app_configuration.verdictai.endpoint
}

output "verdictai_key_vault_uri" {
  description = "Nonsecret URI of the VerdictAI Key Vault"
  value       = azurerm_key_vault.verdictai.vault_uri
}
