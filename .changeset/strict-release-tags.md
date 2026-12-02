---
"@fingerprint/terraform-fastly-compute-proxy": patch
---

Skip Compute package release tags with leading zeros, like `v0.4.01`. Before, such a tag next to `v0.4.1` failed the plan with "Duplicate object key". A pinned `asset_version` with leading zeros is now rejected.
