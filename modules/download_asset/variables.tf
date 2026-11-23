variable "repository_organization_name" {
  type    = string
  default = "fingerprintjs"
}

variable "repository_name" {
  type    = string
  default = "fastly-compute-proxy"
}

variable "asset_version" {
  type     = string
  default  = "latest"
  nullable = false
}

variable "compute_asset_name" {
  type    = string
  default = "fingerprint-fastly-compute-proxy-integration.tar.gz"
}

variable "service_id" {
  type        = string
  description = "ID of the Fastly Compute service. A new ID downloads the package again"
}

variable "github_token" {
  type        = string
  default     = null
  sensitive   = true
  description = "Optional GitHub token for listing the release tags"
}
