# Azure resource group
variable "resource_group_name" {
  description = "Existing Azure resource group name"
  type        = string
}

# Azure region for AKS
variable "location" {
  description = "Azure region for AKS"
  type        = string
  default     = "eastus"
}

# AKS cluster name
variable "aks_cluster_name" {
  description = "Name of the AKS cluster"
  type        = string
}

# Kubernetes node VM size
variable "aks_node_vm_size" {
  description = "VM size for AKS worker nodes"
  type        = string
}

# Number of worker nodes
variable "aks_node_count" {
  description = "Number of AKS worker nodes"
  type        = number
  default     = 1
}

# PostgreSQL Flexible Server name
variable "postgres_server_name" {
  description = "Azure PostgreSQL Flexible Server name"
  type        = string
}

# PostgreSQL version
variable "postgres_version" {
  description = "PostgreSQL engine version"
  type        = string
  default     = "16"
}

# PostgreSQL compute SKU
variable "postgres_sku_name" {
  description = "PostgreSQL Flexible Server compute SKU"
  type        = string
}

# PostgreSQL storage capacity
variable "postgres_storage_mb" {
  description = "PostgreSQL storage in MB"
  type        = number
}

# Azure region for PostgreSQL Flexible Server
variable "postgres_location" {
  description = "Azure region for PostgreSQL"
  type        = string
}

variable "private_vnet_name" {
  description = "Name of the VerdictAI private networking VNet"
  type        = string
}

variable "private_vnet_address_space" {
  description = "Address space for the private VNet"
  type        = list(string)
}

variable "private_endpoint_subnet_name" {
  description = "Subnet name for Azure Private Endpoints"
  type        = string
}

variable "private_endpoint_subnet_prefix" {
  description = "Address prefix for the private endpoint subnet"
  type        = string
}

variable "aks_vnet_name" {
  description = "Name of the existing AKS virtual network"
  type        = string
}

variable "postgres_entra_admin_name" {
  description = "Microsoft Entra administrator principal name"
  type        = string
}

output "verdictai_backend_identity_client_id" {
  description = "Client ID of the VerdictAI backend managed identity"
  value       = azurerm_user_assigned_identity.verdictai_backend.client_id
}