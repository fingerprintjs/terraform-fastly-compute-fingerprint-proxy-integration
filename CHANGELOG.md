## 2.0.0

### Major Changes

- The module no longer configures the `fastly` provider, so it can be used with `count`, `for_each` and `depends_on`. Configure `provider "fastly"` in your own configuration and remove `fastly_api_token` from the module block. ([0663e1b](https://github.com/fingerprintjs/terraform-fastly-compute-fingerprint-proxy-integration/commit/0663e1bbc2a237e64a38dedfa1544a5e0f40c823))
- The module now picks the Compute package release at plan time and downloads it again when a new release is out, so `terraform apply` keeps the integration up to date. It only uses v0.4.x releases of the package, so a future v0.5 package with breaking changes is never applied by this major version. `asset_version` accepts `"latest"` or a v0.4.x tag. Replace `download_asset = false` with the new `custom_package` variable. The `terraform apply -target` step and the `integrations/github` provider are no longer needed. ([ce0ea07](https://github.com/fingerprintjs/terraform-fastly-compute-fingerprint-proxy-integration/commit/ce0ea07254841d84e365669546a1a8beaa54214d))
- Remove the `kv_store_enabled` and `kv_store_prefix` variables. They had no effect since v1.1.0. Remove them from the module block if you set them. ([88f1c7f](https://github.com/fingerprintjs/terraform-fastly-compute-fingerprint-proxy-integration/commit/88f1c7f76ff48b1488dff585a6ed20d229d77b5c))

### Minor Changes

- Add the `force_destroy` variable. It defaults to `true`, the value the module used before. Set it to `false` to protect the Fastly service from being deleted. ([d6b5744](https://github.com/fingerprintjs/terraform-fastly-compute-fingerprint-proxy-integration/commit/d6b57444257f16f739d31183a5e080623f6e44c9))
- Add the optional `github_token` variable. The module sends it when it lists the Compute package releases, so plans don't hit GitHub's limit of 60 unauthenticated requests per hour per IP. ([c655d0f](https://github.com/fingerprintjs/terraform-fastly-compute-fingerprint-proxy-integration/commit/c655d0ff14cdc29f3788807b497172b7ee264b8f))
- Add module outputs: `service_id`, `service_name`, `active_version`, `package_version`, `secret_store_id`, `secret_store_name`, `config_store_id`, `integration_domain` and `integration_url`. Add an example that deploys several integrations with `for_each`. ([8f8e79f](https://github.com/fingerprintjs/terraform-fastly-compute-fingerprint-proxy-integration/commit/8f8e79fcd42291e2cd83e1167aeeba29af342f66))

### Patch Changes

- Fix `terraform import` of the empty Compute service failing with `Attempt to get attribute from null value` in the `integration_domain` output. An empty service has no domain until the first apply. ([2b52b14](https://github.com/fingerprintjs/terraform-fastly-compute-fingerprint-proxy-integration/commit/2b52b142f47d4151a089e9c5df33f2a5b87491f7))
- Check inputs at plan time and make the error messages clearer:

  - An empty or malformed `service_id` fails the plan. Before, an empty one planned to replace the Secret Store and Config Store.
  - A value with a scheme or path, like `https://metrics.yourwebsite.com`, in `integration_domain` or `fpjs_backend_url` fails before Fastly rejects it.
  - The `integration_name` error message mentions underscores.
  - When GitHub rate-limits the release lookup, the error says to set `github_token`. ([fcb0602](https://github.com/fingerprintjs/terraform-fastly-compute-fingerprint-proxy-integration/commit/fcb0602f6c850c6ea378b8a3f85f5ae323984e50))

- Build the `integration_url` output from the domain of the Fastly service, so resources that use it wait for the service to be created. ([5a5d018](https://github.com/fingerprintjs/terraform-fastly-compute-fingerprint-proxy-integration/commit/5a5d0185f5a0ec11da47b42d05336f0c1c14d548))
- Fix removing `agent_script_download_path` and `get_result_path`. Terraform deleted the Config Store before the service update that unlinks it, so every apply failed with `404 Record not found`. Now the service is updated first and the store is deleted after, together with its entries. The first apply after the upgrade updates an existing Config Store in place to allow this. Apply that before you remove the paths. ([efab57f](https://github.com/fingerprintjs/terraform-fastly-compute-fingerprint-proxy-integration/commit/efab57f6d9f792757f1042bcaec4b96eec011e11))

## 2.0.0-rc.2

### Patch Changes

- Limit `hashicorp/http` to versions 3.4.0 through 3.6.3 while HashiCorp investigates its CI incident ([HCSEC-2026-64](https://discuss.hashicorp.com/t/hcsec-2026-64-security-update-regarding-hashicorp-ci-systems-updated-december-8-2026/78844)). A later release lifts this limit. Until then, `terraform init` fails if another module in your configuration needs a newer `hashicorp/http`. ([9e68f34](https://github.com/fingerprintjs/terraform-fastly-compute-fingerprint-proxy-integration/commit/9e68f34730392b10c28fbfcfd5c5be6c0462571a))

## 2.0.0-rc.1

### Patch Changes

- Fix `terraform import` of the empty Compute service failing with `Attempt to get attribute from null value` in the `integration_domain` output. An empty service has no domain until the first apply. ([2b52b14](https://github.com/fingerprintjs/terraform-fastly-compute-fingerprint-proxy-integration/commit/2b52b142f47d4151a089e9c5df33f2a5b87491f7))
- Check inputs at plan time and make the error messages clearer:

  - An empty or malformed `service_id` fails the plan. Before, an empty one planned to replace the Secret Store and Config Store.
  - A value with a scheme or path, like `https://metrics.yourwebsite.com`, in `integration_domain` or `fpjs_backend_url` fails before Fastly rejects it.
  - The `integration_name` error message mentions underscores.
  - When GitHub rate-limits the release lookup, the error says to set `github_token`. ([fcb0602](https://github.com/fingerprintjs/terraform-fastly-compute-fingerprint-proxy-integration/commit/fcb0602f6c850c6ea378b8a3f85f5ae323984e50))

- Build the `integration_url` output from the domain of the Fastly service, so resources that use it wait for the service to be created. ([5a5d018](https://github.com/fingerprintjs/terraform-fastly-compute-fingerprint-proxy-integration/commit/5a5d0185f5a0ec11da47b42d05336f0c1c14d548))
- Fix removing `agent_script_download_path` and `get_result_path`. Terraform deleted the Config Store before the service update that unlinks it, so every apply failed with `404 Record not found`. Now the service is updated first and the store is deleted after, together with its entries. The first apply after the upgrade updates an existing Config Store in place to allow this. Apply that before you remove the paths. ([efab57f](https://github.com/fingerprintjs/terraform-fastly-compute-fingerprint-proxy-integration/commit/efab57f6d9f792757f1042bcaec4b96eec011e11))

## 2.0.0-rc.0

### Major Changes

- The module no longer configures the `fastly` provider, so it can be used with `count`, `for_each` and `depends_on`. Configure `provider "fastly"` in your own configuration and remove `fastly_api_token` from the module block. ([0663e1b](https://github.com/fingerprintjs/terraform-fastly-compute-fingerprint-proxy-integration/commit/0663e1bbc2a237e64a38dedfa1544a5e0f40c823))
- The module now picks the Compute package release at plan time and downloads it again when a new release is out, so `terraform apply` keeps the integration up to date. It only uses v0.4.x releases of the package, so a future v0.5 package with breaking changes is never applied by this major version. `asset_version` accepts `"latest"` or a v0.4.x tag. Replace `download_asset = false` with the new `custom_package` variable. The `terraform apply -target` step and the `integrations/github` provider are no longer needed. ([ce0ea07](https://github.com/fingerprintjs/terraform-fastly-compute-fingerprint-proxy-integration/commit/ce0ea07254841d84e365669546a1a8beaa54214d))
- Remove the `kv_store_enabled` and `kv_store_prefix` variables. They had no effect since v1.1.0. Remove them from the module block if you set them. ([88f1c7f](https://github.com/fingerprintjs/terraform-fastly-compute-fingerprint-proxy-integration/commit/88f1c7f76ff48b1488dff585a6ed20d229d77b5c))

### Minor Changes

- Add the `force_destroy` variable. It defaults to `true`, the value the module used before. Set it to `false` to protect the Fastly service from being deleted. ([d6b5744](https://github.com/fingerprintjs/terraform-fastly-compute-fingerprint-proxy-integration/commit/d6b57444257f16f739d31183a5e080623f6e44c9))
- Add the optional `github_token` variable. The module sends it when it lists the Compute package releases, so plans don't hit GitHub's limit of 60 unauthenticated requests per hour per IP. ([c655d0f](https://github.com/fingerprintjs/terraform-fastly-compute-fingerprint-proxy-integration/commit/c655d0ff14cdc29f3788807b497172b7ee264b8f))
- Add module outputs: `service_id`, `service_name`, `active_version`, `package_version`, `secret_store_id`, `secret_store_name`, `config_store_id`, `integration_domain` and `integration_url`. Add an example that deploys several integrations with `for_each`. ([8f8e79f](https://github.com/fingerprintjs/terraform-fastly-compute-fingerprint-proxy-integration/commit/8f8e79fcd42291e2cd83e1167aeeba29af342f66))

## 1.1.0

### Minor Changes

- Make `agent_script_download_path` and `get_result_path` optional with null defaults. Config store and its entries are now conditionally created only when at least one entry has a non-default value. Remove `fpjs_cdn_url` variable and its associated backend. ([a754095](https://github.com/fingerprintjs/terraform-fastly-compute-fingerprint-proxy-integration/commit/a7540951f63cda9dbd3df9e68c8dedb552c5bb1f))
- Add `region` variable (`us`, `eu`, `ap`). When set, a single backend named `fingerprint` is created for the specified region and legacy regional backends are removed. When not set, legacy backends are kept for backward compatibility with a deprecation warning. ([9eab44b](https://github.com/fingerprintjs/terraform-fastly-compute-fingerprint-proxy-integration/commit/9eab44b7211a5017fd4b264d81d93e50f48be68a))
- Remove plugin system and KV store support as the plugin system has been removed from fastly-compute-proxy v4. `kv_store_enabled` and `kv_store_prefix` are kept as no-op variables for backward compatibility and will be removed in a future major version. ([9e89b9e](https://github.com/fingerprintjs/terraform-fastly-compute-fingerprint-proxy-integration/commit/9e89b9e2f142322d4dce80bdb1ad47a02d49ba4c))

## 1.0.0

### Minor Changes

- add example ([d55e148](https://github.com/fingerprintjs/terraform-fastly-compute-fingerprint-proxy-integration/commit/d55e148f531599d5b3a66f9e90ac8d584c62d2cd))
- add variable manage_fastly_config_store_entries ([760f4cd](https://github.com/fingerprintjs/terraform-fastly-compute-fingerprint-proxy-integration/commit/760f4cd2c3ea6f41eaceb934eface98ac0bbefb6))
- remove fastly secret store item ([d4a2283](https://github.com/fingerprintjs/terraform-fastly-compute-fingerprint-proxy-integration/commit/d4a228396503bc8f07c3e4aa3780de26baca9fd8))

### Patch Changes

- trigger initial release ([d7b97b2](https://github.com/fingerprintjs/terraform-fastly-compute-fingerprint-proxy-integration/commit/d7b97b2f5481cb221d5a2d47882861e648635a1f))
- update backends for compute compatability ([44b7966](https://github.com/fingerprintjs/terraform-fastly-compute-fingerprint-proxy-integration/commit/44b7966d42b6b5bb12d268f27181628b897f4622))
