# Reference the existing Azure resource group.
# Terraform will not create or manage this resource group.
data "azurerm_resource_group" "verdictai" {
  name = var.resource_group_name
}

# Create AKS cluster for VerdictAI
resource "azurerm_kubernetes_cluster" "verdictai" {
  name                = var.aks_cluster_name
  location            = var.location
  resource_group_name = data.azurerm_resource_group.verdictai.name
  dns_prefix          = var.aks_cluster_name
  # Enable secure identity federation for Kubernetes workloads
  oidc_issuer_enabled       = true
  workload_identity_enabled = true

  sku_tier = "Free"

  # Default Kubernetes worker node pool
  default_node_pool {
    name            = "system"
    node_count      = var.aks_node_count
    vm_size         = var.aks_node_vm_size
    os_disk_size_gb = 64
    # Configure AKS node upgrade behavior
    upgrade_settings {
      max_surge = "10%"
    }
  }

  # Azure-managed identity
  identity {
    type = "SystemAssigned"
  }

  tags = {
    environment = "dev"
    project     = "VerdictAI"
  }

}

# Reference the existing Azure Container Registry
data "azurerm_container_registry" "verdictai" {
  name                = "verdictaiacrdev"
  resource_group_name = var.resource_group_name
}

# Allow AKS nodes to pull container images from ACR
resource "azurerm_role_assignment" "aks_acr_reader" {
  scope                = data.azurerm_container_registry.verdictai.id
  role_definition_name = "Container Registry Repository Reader"
  principal_id         = azurerm_kubernetes_cluster.verdictai.kubelet_identity[0].object_id
  principal_type       = "ServicePrincipal"
}

# Reference the AKS-managed resource group dynamically
data "azurerm_resource_group" "aks_nodes" {
  name = azurerm_kubernetes_cluster.verdictai.node_resource_group
}