---
"@fingerprint/terraform-fastly-compute-proxy": patch
---

Limit `hashicorp/http` to versions 3.4.0 through 3.6.3 while HashiCorp investigates its CI incident ([HCSEC-2026-64](https://discuss.hashicorp.com/t/hcsec-2026-64-security-update-regarding-hashicorp-ci-systems-updated-december-8-2026/78844)). A later release lifts this limit. Until then, `terraform init` fails if another module in your configuration needs a newer `hashicorp/http`.
