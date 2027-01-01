resource "azurerm_user_assigned_identity" "verdictai_backend" {
  name                = "id-verdictai-backend-dev"
  location            = data.azurerm_resource_group.verdictai.location
  resource_group_name = data.azurerm_resource_group.verdictai.name

  tags = {
    environment = "dev"
    project     = "VerdictAI"
  }
}

data "azurerm_kubernetes_cluster" "verdictai" {
  name                = "aks-verdictai-dev"
  resource_group_name = data.azurerm_resource_group.verdictai.name
}

resource "azurerm_federated_identity_credential" "verdictai_backend" {
  name                      = "fic-verdictai-backend-dev"
  user_assigned_identity_id = azurerm_user_assigned_identity.verdictai_backend.id

  audience = ["api://AzureADTokenExchange"]

  issuer = data.azurerm_kubernetes_cluster.verdictai.oidc_issuer_url

  subject = "system:serviceaccount:verdictai-dev:verdictai-backend"
}

# Kubernetes ServiceAccount for VerdictAI backend
resource "kubernetes_service_account_v1" "verdictai_backend" {
  metadata {
    name      = "verdictai-backend"
    namespace = "verdictai-dev"

    # Dynamically reference the Azure managed identity
    annotations = {
      "azure.workload.identity/client-id" = azurerm_user_assigned_identity.verdictai_backend.client_id
    }
  }
}

resource "azurerm_user_assigned_identity" "verdictai_config_provider" {
  name                = "id-verdictai-config-dev"
  location            = data.azurerm_resource_group.verdictai.location
  resource_group_name = data.azurerm_resource_group.verdictai.name

  tags = {
    environment = "dev"
    project     = "VerdictAI"
  }
}

resource "azurerm_federated_identity_credential" "verdictai_config_provider" {
  name                      = "fic-verdictai-config-dev"
  user_assigned_identity_id = azurerm_user_assigned_identity.verdictai_config_provider.id
  audience                  = ["api://AzureADTokenExchange"]
  issuer                    = data.azurerm_kubernetes_cluster.verdictai.oidc_issuer_url
  subject                   = "system:serviceaccount:verdictai-dev:verdictai-config-provider"
}

resource "kubernetes_service_account_v1" "verdictai_config_provider" {
  metadata {
    name      = "verdictai-config-provider"
    namespace = "verdictai-dev"

    annotations = {
      "azure.workload.identity/client-id" = azurerm_user_assigned_identity.verdictai_config_provider.client_id
    }
  }
}