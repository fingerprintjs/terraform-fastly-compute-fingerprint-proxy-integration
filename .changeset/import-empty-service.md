---
"@fingerprint/terraform-fastly-compute-proxy": patch
---

Fix `terraform import` of the empty Compute service failing with `Attempt to get attribute from null value` in the `integration_domain` output. An empty service has no domain until the first apply.
