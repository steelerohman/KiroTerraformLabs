################################################################################
# variables.tf
#
# All input variables for the lab. Sensitive values (address, username,
# password) have no defaults here — supply them in terraform.tfvars or via
# environment variables (TF_VAR_cml_address, TF_VAR_cml_username, etc.).
# Never commit real credentials to source control.
################################################################################

# ---------------------------------------------------------------------------
# CML controller connection
# ---------------------------------------------------------------------------

variable "cml_address" {
  type        = string
  description = "HTTPS URL of the CML controller, e.g. https://192.168.1.100"
}

variable "cml_username" {
  type        = string
  description = "CML username for authentication."
}

variable "cml_password" {
  type        = string
  description = "CML password for authentication."
  sensitive   = true
}

variable "cml_skip_verify" {
  type        = bool
  description = "Skip TLS certificate verification. Set to true for self-signed certs."
  default     = true
}

# ---------------------------------------------------------------------------
# Lab settings
# ---------------------------------------------------------------------------

variable "lab_title" {
  type        = string
  description = "Display name for the lab in the CML UI."
  default     = "Three-Router Lab"
}

variable "lab_description" {
  type        = string
  description = "Optional description shown in the CML UI."
  default     = "Simple three IOSv router topology managed by Terraform."
}

# ---------------------------------------------------------------------------
# Node settings — Milestone 3
# ---------------------------------------------------------------------------

variable "router_definition" {
  type        = string
  description = <<-EOT
    CML node definition for IOSv routers.
    Must exactly match a definition installed on your CML controller.
    Common value: iosv
  EOT
  default     = "iosv"
}

variable "switch_definition" {
  type        = string
  description = <<-EOT
    CML node definition for the IOSvL2 switch.
    Must exactly match a definition installed on your CML controller.
    Common value: iosvl2
  EOT
  default     = "iosvl2"
}

variable "router_ram" {
  type        = number
  description = "RAM in MB to allocate to each IOSv router node."
  default     = 512
}

variable "switch_ram" {
  type        = number
  description = "RAM in MB to allocate to the IOSvL2 switch node."
  default     = 768
}
