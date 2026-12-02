variable "repository_organization_name" {
  type        = string
  default     = "fingerprintjs"
  description = "GitHub organization of the Compute package repository"
}

variable "repository_name" {
  type        = string
  default     = "fastly-compute-proxy"
  description = "GitHub repository that publishes the Compute package releases"
}

variable "asset_version" {
  type        = string
  default     = "latest"
  nullable    = false
  description = "\"latest\" for the newest v0.4.x release of the Compute package, or a v0.4.x release tag to pin"
}

variable "compute_asset_name" {
  type        = string
  default     = "fingerprint-fastly-compute-proxy-integration.tar.gz"
  description = "Name of the Compute package asset in the GitHub release"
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
