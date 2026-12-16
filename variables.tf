variable "nginx_configurations" {
  description = <<EOT
Map of nginx_configurations, attributes below
Required:
    - nginx_deployment_id
    - root_file
Optional:
    - package_data
    - config_file (block):
        - content (required)
        - virtual_path (required)
    - protected_file (block):
        - content (required)
        - virtual_path (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    nginx_deployment_id = string
    root_file           = string
    package_data        = optional(string)
    config_file = optional(list(object({
      content      = string
      virtual_path = string
    })))
    protected_file = optional(list(object({
      content      = string
      virtual_path = string
    })))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.nginx_configurations : (
        can(regex("^(/[^/]+/[^/]+)+$", v.nginx_deployment_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.nginx_configurations : (
        v.config_file == null || alltrue([for item in v.config_file : (can(base64decode(item.content)))])
      )
    ])
    error_message = "must be valid base64"
  }
  validation {
    condition = alltrue([
      for k, v in var.nginx_configurations : (
        v.config_file == null || alltrue([for item in v.config_file : (length(item.virtual_path) > 0)])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.nginx_configurations : (
        v.protected_file == null || alltrue([for item in v.protected_file : (can(base64decode(item.content)))])
      )
    ])
    error_message = "must be valid base64"
  }
  validation {
    condition = alltrue([
      for k, v in var.nginx_configurations : (
        v.protected_file == null || alltrue([for item in v.protected_file : (length(item.virtual_path) > 0)])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.nginx_configurations : (
        v.package_data == null || (length(v.package_data) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.nginx_configurations : (
        length(v.root_file) > 0
      )
    ])
    error_message = "must not be empty"
  }
}

