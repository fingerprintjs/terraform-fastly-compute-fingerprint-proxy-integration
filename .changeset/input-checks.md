---
"@fingerprint/terraform-fastly-compute-proxy": patch
---

Check `service_id`, `integration_domain` and `fpjs_backend_url` at plan time. An empty `service_id` no longer plans to replace the Secret Store and Config Store, and a domain with `https://` fails before Fastly rejects it. Fix the `integration_name` error message, which didn't mention underscores. Say what to do when GitHub rate-limits the release lookup. The minimal example now requires Terraform 1.6, which its `import` block needs.
