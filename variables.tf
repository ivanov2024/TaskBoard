variable "resource_group_name" {
  type        = string
  description = "Resource group name in Azure"
}

variable "resource_group_location" {
  type        = string
  description = "Resource group location in Azure"
  default     = "Spain Central"
}

variable "app_service_plan_name" {
  type        = string
  description = "App Service Plan name in Azure"
}

variable "app_service_name" {
  type        = string
  description = "App Service name in Azure"
}

variable "sql_server_name" {
  type        = string
  description = "SQL Server instance name in Azure"
}

variable "sql_database_name" {
  type        = string
  description = "SQL Database name in Azure"
}

variable "sql_admin_login" {
  type        = string
  description = "SQL Server administrator login username"
}

variable "sql_admin_password" {
  type        = string
  description = "SQL Server administrator login password"
  sensitive   = true
}

variable "firewall_rule_name" {
  type        = string
  description = "Firewall rule name for SQL Server"
  default     = "AllowAzureServices"
}

variable "repo_URL" {
  type        = string
  description = "GitHub repository URL for the TaskBoard app"
}

variable "dotnet_version" {
  type        = string
  description = ".NET version for the app"
  default     = "6.0"
}

variable "sql_server_version" {
  type        = string
  description = "SQL Server version"
  default     = "12.0"
}

variable "sql_database_sku" {
  type        = string
  description = "SQL Database SKU"
  default     = "Basic"
}