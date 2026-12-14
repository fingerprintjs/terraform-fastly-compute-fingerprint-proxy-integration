# Downloads the Fingerprint Compute package from the fastly-compute-proxy GitHub releases.
# Only v0.4.x releases are used: on 0.x a minor release can break. A new line needs a new major of this module.
# The ~4 MB package goes to a file, not the Terraform state.
terraform {
  required_providers {
    http = {
      source  = "hashicorp/http"
      version = ">= 3.4.0, <= 3.6.3" # Capped until HashiCorp closes HCSEC-2026-64
    }
  }
}

locals {
  use_latest             = var.asset_version == "latest"
  supported_release_line = "0.4"
  repository             = "${var.repository_organization_name}/${var.repository_name}"
  tag_prefix             = "v${local.supported_release_line}."
  # Stable v0.4.x tags only, so pre-releases and leading zeros are skipped
  tag_pattern = "^${replace(local.tag_prefix, ".", "\\.")}((?:0|[1-9]\\d*)(?:\\.(?:0|[1-9]\\d*))?)$"

  rate_limit_hint = " This is usually GitHub's limit of 60 requests per hour per IP address. Set the github_token variable to a GitHub token, or pin asset_version to a release tag."
  tags_error_hint_by_status_code = {
    "401" = " Check the github_token variable: GitHub didn't accept the token."
    "403" = local.rate_limit_hint
    "429" = local.rate_limit_hint
  }

  stable_tags = local.use_latest ? [
    for ref in jsondecode(data.http.tags[0].response_body) : trimprefix(ref.ref, "refs/tags/")
    if can(regex(local.tag_pattern, trimprefix(ref.ref, "refs/tags/")))
  ] : []
  # Zero-padded, so a string sort is a version sort
  tags_by_sort_key = {
    for tag in local.stable_tags :
    join(".", [for part in split(".", regex(local.tag_pattern, tag)[0]) : format("%06d", tonumber(part))]) => tag
  }
  sorted_tags = [for key in reverse(sort(keys(local.tags_by_sort_key))) : local.tags_by_sort_key[key]]

  # Up to 3 newest tags to try. A fixed count keeps it known at plan time when depends_on defers the tag lookup
  candidate_count = local.use_latest ? 3 : 1
  candidate_tags = local.use_latest ? [
    for i in range(local.candidate_count) : try(local.sorted_tags[min(i, length(local.sorted_tags) - 1)], "none")
  ] : [var.asset_version]
  candidate_urls = [for tag in local.candidate_tags : "https://github.com/${local.repository}/releases/download/${tag}/${var.compute_asset_name}"]
  selected_index = try([for i, tag in local.candidate_tags : i if data.http.asset_check[i].status_code == 200][0], null)
  selected_tag   = local.selected_index == null ? null : local.candidate_tags[local.selected_index]

  # Relative, so state is the same on every machine. Repository and tag in the path keep instances apart
  filename = "${path.module}/downloads/${local.repository}/${coalesce(local.selected_tag, "none")}/${var.compute_asset_name}"
}

data "http" "tags" {
  count = local.use_latest ? 1 : 0
  url   = "https://api.github.com/repos/${local.repository}/git/matching-refs/tags/${local.tag_prefix}"
  request_headers = merge(
    { Accept = "application/vnd.github+json" },
    var.github_token == null ? {} : { Authorization = "Bearer ${var.github_token}" },
  )

  lifecycle {
    postcondition {
      condition     = self.status_code == 200
      error_message = "Could not list the ${local.tag_prefix}x tags of ${local.repository}. GitHub returned HTTP ${self.status_code}.${lookup(local.tags_error_hint_by_status_code, self.status_code, "")}"
    }
  }
}

# HEAD only, so the package doesn't end up in Terraform state
data "http" "asset_check" {
  count  = local.candidate_count
  url    = local.candidate_urls[count.index]
  method = "HEAD"

  lifecycle {
    precondition {
      condition     = local.use_latest || can(regex(local.tag_pattern, var.asset_version))
      error_message = "asset_version must be \"latest\" or a ${local.tag_prefix}x release tag, got \"${var.asset_version}\"."
    }
    # 404: asset not uploaded yet, try the next tag
    postcondition {
      condition     = contains([200, 404], self.status_code)
      error_message = "Could not check ${var.compute_asset_name} in release ${local.candidate_tags[count.index]} of ${local.repository}. GitHub returned HTTP ${self.status_code}."
    }
  }
}

# Downloads again when the release or service changes: the file can be missing on a fresh CI runner,
# and a new service needs an upload. Instances share the folder, so each download uses its own temp file.
resource "terraform_data" "download" {
  input            = local.filename
  triggers_replace = [local.filename, var.service_id]

  # Environment variables, so the values can't run as shell code
  provisioner "local-exec" {
    command = <<EOT
      set -e
      dir="$(dirname "$FILENAME")"
      mkdir -p "$dir"
      tmp="$(mktemp "$dir/.download.XXXXXX")"
      trap 'rm -f "$tmp"' EXIT
      curl -fsSL --retry 3 -o "$tmp" "$URL"
      mv -f "$tmp" "$FILENAME"
    EOT
    environment = {
      FILENAME = local.filename
      URL      = local.candidate_urls[local.selected_index]
    }
  }

  lifecycle {
    precondition {
      condition     = !local.use_latest || length(local.sorted_tags) > 0
      error_message = "${local.repository} has no stable ${local.tag_prefix}x release."
    }
    precondition {
      condition     = local.selected_tag != null
      error_message = "${var.compute_asset_name} is missing from release ${join(", ", distinct(local.candidate_tags))} of ${local.repository}."
    }
  }
}
