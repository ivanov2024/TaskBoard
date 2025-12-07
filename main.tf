terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
}

provider "azurerm" {
  features {}
}

# Generate random integer for unique names if needed
resource "random_integer" "suffix" {
  min = 10000
  max = 99999
}

locals {
  # Use variables directly or append random suffix
  rg_name     = var.resource_group_name
  location    = var.resource_group_location
  asp_name    = var.app_service_plan_name
  app_name    = var.app_service_name
  sql_name    = var.sql_server_name
  db_name     = var.sql_database_name
}

# Create Resource Group
resource "azurerm_resource_group" "rg" {
  name     = local.rg_name
  location = local.location
  
  tags = {
    environment = "development"
    project     = "taskboard"
    managed-by  = "terraform"
  }
}

# Create App Service Plan
resource "azurerm_service_plan" "asp" {
  name                = local.asp_name
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  os_type             = "Linux"
  sku_name            = "F1"  # Free tier
  
  tags = azurerm_resource_group.rg.tags
}

# Create Linux Web App
resource "azurerm_linux_web_app" "app" {
  name                = local.app_name
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  service_plan_id     = azurerm_service_plan.asp.id
  
  site_config {
    always_on = false  # Required for Free tier
    
    application_stack {
      dotnet_version = var.dotnet_version
    }
  }
  
  # Connection string for SQL Database
  connection_string {
    name  = "DefaultConnection"
    type  = "SQLAzure"
    value = "Data Source=tcp:${azurerm_mssql_server.sql.fully_qualified_domain_name},1433;Initial Catalog=${azurerm_mssql_database.db.name};User ID=${var.sql_admin_login};Password=${var.sql_admin_password};Trusted_Connection=False; MultipleActiveResultSets=True;"
  }
  
  app_settings = {
    "ASPNETCORE_ENVIRONMENT" = "Production"
  }
  
  depends_on = [
    azurerm_mssql_database.db,
    azurerm_mssql_firewall_rule.allow_azure
  ]
  
  tags = azurerm_resource_group.rg.tags
}

# Create SQL Server
resource "azurerm_mssql_server" "sql" {
  name                         = local.sql_name
  resource_group_name          = azurerm_resource_group.rg.name
  location                     = azurerm_resource_group.rg.location
  version                      = var.sql_server_version
  administrator_login          = var.sql_admin_login
  administrator_login_password = var.sql_admin_password
  
  tags = azurerm_resource_group.rg.tags
}

# Create SQL Database
resource "azurerm_mssql_database" "db" {
  name         = local.db_name
  server_id    = azurerm_mssql_server.sql.id
  collation    = "SQL_Latin1_General_CP1_CI_AS"
  license_type = "LicenseIncluded"
  sku_name     = var.sql_database_sku
  zone_redundant = false
  
  tags = azurerm_resource_group.rg.tags
}

# Create Firewall Rule to allow Azure services
resource "azurerm_mssql_firewall_rule" "allow_azure" {
  name             = var.firewall_rule_name
  server_id        = azurerm_mssql_server.sql.id
  start_ip_address = "0.0.0.0"
  end_ip_address   = "0.0.0.0"
}

# Deploy code from GitHub repository
resource "azurerm_app_service_source_control" "github" {
  app_id                 = azurerm_linux_web_app.app.id
  repo_url               = var.repo_URL
  branch                 = "main"
  use_manual_integration = true
  
  depends_on = [azurerm_linux_web_app.app]
}