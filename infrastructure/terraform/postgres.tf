# Retrieve the current Azure tenant information
data "azurerm_client_config" "current" {}

# PostgreSQL Flexible Server for VerdictAI
resource "azurerm_postgresql_flexible_server" "verdictai" {
  name                = var.postgres_server_name
  resource_group_name = data.azurerm_resource_group.verdictai.name
  location            = var.postgres_location

  version    = var.postgres_version
  sku_name   = var.postgres_sku_name
  storage_mb = var.postgres_storage_mb

  # Disable public database connectivity
  public_network_access_enabled = false

  # Enable Microsoft Entra authentication
  authentication {
    active_directory_auth_enabled = true
    password_auth_enabled         = false
    tenant_id                     = data.azurerm_client_config.current.tenant_id
  }

  # Initial development backup configuration
  backup_retention_days = 7

  # Prevent Terraform from changing the Azure-assigned availability zone
  lifecycle {
    ignore_changes = [zone]
  }

  tags = {
    environment = "dev"
    project     = "VerdictAI"
  }
}

# Configure Microsoft Entra administrator for PostgreSQL
resource "azurerm_postgresql_flexible_server_active_directory_administrator" "verdictai" {
  server_name         = azurerm_postgresql_flexible_server.verdictai.name
  resource_group_name = data.azurerm_resource_group.verdictai.name

  tenant_id      = data.azurerm_client_config.current.tenant_id
  object_id      = data.azurerm_client_config.current.object_id
  principal_name = var.postgres_entra_admin_name
  principal_type = "User"
}

# Private endpoint for PostgreSQL Flexible Server
resource "azurerm_private_endpoint" "postgres" {
  name                = "pe-verdictai-postgres-dev"
  location            = azurerm_virtual_network.private.location
  resource_group_name = data.azurerm_resource_group.verdictai.name
  subnet_id           = azurerm_subnet.private_endpoints.id

  # Connect the endpoint to PostgreSQL
  private_service_connection {
    name                           = "psc-verdictai-postgres"
    private_connection_resource_id = azurerm_postgresql_flexible_server.verdictai.id
    subresource_names              = ["postgresqlServer"]
    is_manual_connection           = false
  }

  # Register PostgreSQL private DNS records
  private_dns_zone_group {
    name                 = "postgres-dns-zone-group"
    private_dns_zone_ids = [azurerm_private_dns_zone.postgres.id]
  }

  tags = {
    environment = "dev"
    project     = "VerdictAI"
  }
}

# Application database for VerdictAI
resource "azurerm_postgresql_flexible_server_database" "verdictai" {
  name      = "verdictai"
  server_id = azurerm_postgresql_flexible_server.verdictai.id

  charset   = "UTF8"
  collation = "en_US.utf8"
}