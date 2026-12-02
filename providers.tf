################################################################################
# providers.tf
#
# Declares the required Terraform version and configures the CiscoDevNet/cml2
# provider.
#
# Provider version is pinned to ~> 0.8.5 because provider versions 0.9.0 and
# later require CML 2.9+. Version 0.8.5 is the last release that supports
# CML 2.8. Update the version constraint when you upgrade CML.
#
# Reference:
#   https://registry.terraform.io/providers/CiscoDevNet/cml2/latest/docs
################################################################################

terraform {
  required_version = ">= 1.0"

  required_providers {
    cml2 = {
      source  = "CiscoDevNet/cml2"
      version = "~> 0.8.5"
    }
  }
}

provider "cml2" {
  # Base URL of your CML controller. Must begin with https://.
  address = var.cml_address

  # Authentication: username + password.
  # Terraform re-authenticates on every run with this method.
  # For faster runs you can switch to a JWT token (see variables.tf).
  username = var.cml_username
  password = var.cml_password

  # Set to true if your CML controller uses a self-signed certificate.
  # Set to false (or omit) when you have a trusted certificate.
  skip_verify = var.cml_skip_verify

  # Named configurations were introduced in CML 2.7. Keeping this false
  # uses the classic single-config model, which works for IOSv.
  named_configs = false
}
