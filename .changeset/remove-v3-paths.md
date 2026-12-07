---
"@fingerprint/terraform-fastly-compute-proxy": patch
---

Fix removing `agent_script_download_path` and `get_result_path`. Terraform deleted the Config Store before the service update that unlinks it, so every apply failed with `404 Record not found`. Now the service is updated first and the store is deleted after, together with its entries. The first apply after the upgrade updates an existing Config Store in place to allow this. Apply that before you remove the paths.
