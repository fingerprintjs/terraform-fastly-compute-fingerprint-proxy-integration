---
"@fingerprint/terraform-fastly-compute-proxy": major
---

Remove the `kv_store_enabled` and `kv_store_prefix` variables. They had no effect since v1.1.0. Remove them from the module block if you set them.
