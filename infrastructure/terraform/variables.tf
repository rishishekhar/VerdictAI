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