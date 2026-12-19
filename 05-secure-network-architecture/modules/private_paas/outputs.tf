output "sql_server_fqdn" {
  description = "Azure SQL Server FQDN (resolves privately via Private DNS Zone)."
  value       = azurerm_mssql_server.this.fully_qualified_domain_name
}

output "sql_private_endpoint_ip" {
  description = "Private IP address assigned to the Azure SQL Private Endpoint."
  value       = azurerm_private_endpoint.sql.private_service_connection[0].private_ip_address
}

output "storage_account_name" {
  description = "Name of the private-only Storage Account."
  value       = azurerm_storage_account.private.name
}

output "blob_private_endpoint_ip" {
  description = "Private IP address assigned to the Blob Storage Private Endpoint."
  value       = azurerm_private_endpoint.blob.private_service_connection[0].private_ip_address
}
