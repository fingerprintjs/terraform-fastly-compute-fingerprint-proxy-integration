---
"@fingerprint/terraform-fastly-compute-proxy": patch
---

Check inputs at plan time and make the error messages clearer:

- An empty or malformed `service_id` fails the plan. Before, an empty one planned to replace the Secret Store and Config Store.
- A value with a scheme or path, like `https://metrics.yourwebsite.com`, in `integration_domain` or `fpjs_backend_url` fails before Fastly rejects it.
- The `integration_name` error message mentions underscores.
- When GitHub rate-limits the release lookup, the error says to set `github_token`.
