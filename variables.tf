variable "cosmosdb_postgresql_roles" {
  description = <<EOT
Map of cosmosdb_postgresql_roles, attributes below
Required:
    - cluster_id
    - name
    - password (or both of the two fields below)
    - password_key_vault_id (with password_key_vault_secret_name, reads password from Key Vault instead)
    - password_key_vault_secret_name (with password_key_vault_id, reads password from Key Vault instead)
Optional:
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
EOT

  type = map(object({
    cluster_id                     = string
    name                           = string
    password                       = optional(string)
    password_key_vault_id          = optional(string)
    password_key_vault_secret_name = optional(string)
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_postgresql_roles : (
        v.password != null || (v.password_key_vault_id != null && v.password_key_vault_secret_name != null)
      )
    ])
    error_message = "must set password, or both password_key_vault_id and password_key_vault_secret_name"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_postgresql_roles : (
        (v.password_key_vault_id == null) == (v.password_key_vault_secret_name == null)
      )
    ])
    error_message = "must set both password_key_vault_id and password_key_vault_secret_name, or neither"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_postgresql_roles : (
        can(regex("^[a-z0-9]{1,63}$", v.name))
      )
    ])
    error_message = "must be between 1 and 63 characters in length and only contain lower case letters and numbers"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_postgresql_roles : (
        can(regex("^(/[^/]+/[^/]+)+$", v.cluster_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_postgresql_roles : (
        v.password == null || (length(v.password) >= 8 && length(v.password) <= 256)
      )
    ])
    error_message = "must be between 8 and 256 characters"
  }
}

