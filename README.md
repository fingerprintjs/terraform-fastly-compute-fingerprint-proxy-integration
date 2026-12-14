<p align="center">
<a href="https://fingerprint.com">
<picture>
<source media="(prefers-color-scheme: dark)" srcset="https://fingerprintjs.github.io/home/resources/logo_light.svg" />
<source media="(prefers-color-scheme: light)" srcset="https://fingerprintjs.github.io/home/resources/logo_dark.svg" />
<img src="https://fingerprintjs.github.io/home/resources/logo_dark.svg" alt="Fingerprint logo" width="312px" />
</picture>
</a>
</p>

<p align="center">
<a href="https://registry.terraform.io/modules/fingerprintjs/compute-fingerprint-proxy-integration/fastly/latest"><img src="https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fregistry.terraform.io%2Fv2%2Fmodules%2Ffingerprintjs%2Fcompute-fingerprint-proxy-integration%2Ffastly%3Finclude%3Dlatest-version&query=%24.included%5B0%5D.attributes.version&prefix=v&label=Terraform" alt="Current version"></a>
<a href="https://github.com/fingerprintjs/terraform-fastly-compute-fingerprint-proxy-integration"><img src="https://img.shields.io/github/v/release/fingerprintjs/terraform-fastly-compute-fingerprint-proxy-integration" alt="Current version"></a>
<a href="https://opensource.org/licenses/MIT"><img src="https://img.shields.io/:license-mit-blue.svg" alt="MIT license"></a>
<a href="https://discord.gg/39EpE2neBg"><img src="https://img.shields.io/discord/852099967190433792?style=logo&label=Discord&logo=Discord&logoColor=white" alt="Discord server"></a>
</p>

# Fingerprint Fastly Compute Integration (Terraform module)

[Fingerprint](https://fingerprint.com/) is a device intelligence platform offering industry-leading accuracy.

Fingerprint Fastly Compute Integration is responsible for

- Proxying download requests of the latest Fingerprint JS Agent between your site and Fingerprint CDN.
- Proxying identification requests and responses between your site and Fingerprint's APIs.

This [improves](https://docs.fingerprint.com/docs/fastly-compute-proxy-integration#the-benefits-of-using-the-fastly-compute-proxy-integration) both accuracy and reliability of visitor identification and bot detection on your site.

You can install the Fastly Compute proxy integration [manually](https://docs.fingerprint.com/docs/deploy-fastly-compute-manually) or as [a Terraform module](https://registry.terraform.io/modules/fingerprintjs/compute-fingerprint-proxy-integration/fastly/latest) included in this repository. For more details, see the [full documentation](https://docs.fingerprint.com/docs/fastly-compute-proxy-integration).

## Requirements

- [Fastly](https://www.fastly.com/signup) Account
- [Terraform CLI](https://developer.hashicorp.com/terraform/install).
- [Fastly API Token](https://manage.fastly.com/account/tokens)

> [!IMPORTANT]  
> The Fastly Compute Proxy Integration is exclusively supported for customers on the Enterprise Plan. Other customers are encouraged to use [Custom subdomain setup](https://docs.fingerprint.com/docs/custom-subdomain-setup) or [Cloudflare Proxy Integration](https://docs.fingerprint.com/docs/cloudflare-integration).

> [!WARNING]  
> The underlying data contract in the identification logic can change to keep up with browser updates. Using the Fastly Compute Proxy Integration might require occasional manual updates on your side. Ignoring these updates will lead to lower accuracy or service disruption.

## How to install

### 1. Create an empty Fastly Compute Service

Create an empty Fastly Compute service, for example, using the [Fastly web interface](https://manage.fastly.com/compute/new). Note down the service ID.

### 2. Install the Terraform module

Add the module to your Terraform file (for example, `main.tf`) and configure it with your empty service ID, integration domain, and other required values.
The module uses the `fastly` provider from your configuration, so configure the provider with your Fastly API token:

```terraform
terraform {
  required_version = ">=1.5"
  required_providers {
    fastly = {
      source  = "fastly/fastly"
      version = ">= 7.1.0"
    }
  }
}

provider "fastly" {
  # To use the FASTLY_API_KEY environment variable instead, leave out api_key.
  # When api_key is set, the provider ignores FASTLY_API_KEY.
  api_key = "FASTLY_API_TOKEN"
}

module "fingerprint_fastly_compute_integration" {
  source                     = "fingerprintjs/compute-fingerprint-proxy-integration/fastly"
  version                    = "~> 2.0"
  service_id                 = "EMPTY_FASTLY_COMPUTE_SERVICE_ID"
  integration_domain         = "metrics.yourwebsite.com"
  region                     = "us" # or "eu" or "ap"
}
```

* Set `region` to the region of your Fingerprint workspace. Without it, the module uses the deprecated regional backends: requests from EU and AP workspaces then go to the US API, get rejected, and the JavaScript agent quietly falls back to calling Fingerprint directly.
* The module renames the service to `integration_name`, which defaults to `fingerprint-fastly-compute-proxy-integration`. Set it to keep your own service name.
* Set `agent_script_download_path` and `get_result_path` only if you still use JavaScript agent v3.

You can see the full list of the Terraform module's variables below:

| Variable                             | Description                                                                                                                                                                                    | Required | Example                                                 |
|--------------------------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|----------|---------------------------------------------------------|
| `service_id`                         | ID of your empty Fastly Compute service                                                                                                                                                        | Required | `"SU1Z0isxPaozGVKXdv0eY"`                               |
| `agent_script_download_path`         | Path to serve agent script from your domain (only when supporting JS Agent v3)                                                                                                                 | Optional | `"4fs80xgx"`                                            |
| `get_result_path`                    | Path to serve identification and browser cache requests (only when supporting JS Agent v3)                                                                                                     | Optional | `"vpyr9bev"`                                            |
| `integration_domain`                 | Domain used for your proxy integration                                                                                                                                                         | Required | `"metrics.yourwebsite.com"`                             |
| `integration_name`                   | Name of Fastly service                                                                                                                                                                         | Optional | `"fingerprint-fastly-compute-proxy-integration"`        |
| `compute_asset_name`                 | Name of the package asset in the GitHub release                                                                                                                                                | Optional | `"fingerprint-fastly-compute-proxy-integration.tar.gz"` |
| `asset_version`                      | `"latest"` for the newest v0.4.x release of the Compute package, or a v0.4.x release tag to pin                                                                                                | Optional | `"v0.4.2"`                                              |
| `custom_package`                     | Your own Compute package. When set, the module doesn't download the official package                                                                                                           | Optional | `{ filename = "custom.tar.gz" }`                        |
| `github_token`                       | Optional GitHub token for listing the package releases, so plans don't hit the limit of 60 requests per hour per IP. Needs no scopes. Stored in plain text in Terraform state, see [GitHub token](#github-token) | Optional | `"ghp_..."`                                             |
| `region`                             | Region for the Fingerprint API. One of: `us`, `eu`, `ap`. When set, a single `fingerprint` backend is created. When null, legacy regional backends are used (deprecated)                       | Optional | `"eu"`                                                  |
| `fpjs_backend_url`                   | Domain for Ingress endpoint & browser cache endpoint                                                                                                                                           | Optional | `"api.fpjs.io"`                                         |
| `manage_fastly_config_store_entries` | Manage Fastly Config Store entries via terraform, see [Fastly documentation](https://registry.terraform.io/providers/fastly/fastly/latest/docs/resources/configstore_entries#manage_entries-1) | Optional | `false`                                                 |
| `force_destroy`                      | Let Terraform delete the Fastly service while it is active. Set to `false` to protect the service from being deleted                                                                           | Optional | `true`                                                  |

The module has these outputs:

| Output               | Description                                                                                                 |
|----------------------|-------------------------------------------------------------------------------------------------------------|
| `service_id`         | ID of the Fastly Compute service                                                                            |
| `service_name`       | Name of the Fastly Compute service                                                                          |
| `active_version`     | Active version of the Fastly Compute service                                                                |
| `package_version`    | Release tag of the downloaded Compute package, for example `v0.4.2`. Null when `custom_package` is set      |
| `secret_store_id`    | ID of the Fastly Secret Store. Add the `PROXY_SECRET` item to it                                            |
| `secret_store_name`  | Name of the Fastly Secret Store. Add the `PROXY_SECRET` item to it                                          |
| `config_store_id`    | ID of the Fastly Config Store. Null when `agent_script_download_path` and `get_result_path` are not set     |
| `integration_domain` | Domain of the integration, read from the service                                                            |
| `integration_url`    | Integration URL for the JavaScript agent `endpoints` option                                                 |

### 3. Deploy your Terraform changes

1. Initialize the Terraform module

    ```shell
    terraform init
    ```

2. Import the Fastly service

    ```shell
    terraform import \
      module.fingerprint_fastly_compute_integration.fastly_service_compute.fingerprint_integration \
      "<your empty fastly compute service id>"
    ```

3. Apply the changes

    ```shell
    terraform apply
    ```
### 4. Add the proxy secret to your Fastly Secret Store

1. Using the [Fastly web interface](https://manage.fastly.com/compute), open the Secret Store created for your service by Terraform. It will be named `Fingerprint_Compute_Secret_Store_<SERVICE_ID>`.
2. Add a `PROXY_SECRET` item with your Fingerprint proxy secret as the value.

## GitHub token

With `asset_version = "latest"`, every plan lists the Compute package releases through the GitHub API. Without a token, GitHub allows 60 requests per hour per IP address, and CI runners that share IP addresses can hit that limit. The error then says `GitHub returned HTTP 403`. Set `github_token`, or pin `asset_version` to a release tag, which doesn't use the API.

> [!WARNING]
> The `http` provider keeps request headers in Terraform state, so `github_token` is stored in plain text in your state and in saved plans. Use a token with no scopes, or a fine-grained token with read-only access to public repositories, and don't reuse a token that can do more.

## Using a Custom package
 
To use your own `.tar.gz` package instead of downloading the official release, pass its path in `custom_package`:

```diff
module "fingerprint_fastly_compute_integration" {
  # ...
+ custom_package = { filename = "${path.module}/custom-package.tar.gz" }
}
```

The service gets a new package when the content of the file changes.

This is only necessary if you're using [Open Client Response](https://docs.fingerprint.com/docs/open-client-response).

## Examples

This repository also includes an example Terraform project. Use this example only as a reference, and make sure to follow best practices when provisioning Fastly services:

- [Minimal example](./examples/minimal/)
- [Several integrations with `for_each`](./examples/multiple/)

## How to update

To keep your integration up to date, run `terraform apply` regularly:

* With `asset_version = "latest"` (the default), each plan checks the [Compute package releases](https://github.com/fingerprintjs/fastly-compute-proxy/releases) and updates your service to the newest v0.4.x release.
* The integration is still on 0.x, where a new minor version can have breaking changes. So the module never moves to a new minor version line, for example v0.5.x. That needs a new major version of this module.
* Keep the module pinned to one major version, for example `version = "~> 2.0"`, so you move to a new major version only when you change the pin.
* To stay on one release, set `asset_version` to its tag, for example `"v0.4.2"`.
* The module downloads the package with `curl` into its own `downloads` folder only when the release changes. `terraform apply` needs a POSIX shell and `curl` on that machine (on Windows, use WSL).
* Every plan needs access to github.com, also with a pinned `asset_version`. Only `custom_package` works without it.
* If you activate an older service version in the Fastly web interface, Terraform doesn't see the package change. Run `terraform apply` with a changed release, or activate the latest version again in Fastly.

### Upgrading from v1 to v2

v2 no longer configures the `fastly` provider itself. This lets you use the module with `count`, `for_each` and `depends_on`.

1. Add a `provider "fastly"` block with your Fastly API token to your configuration, as shown in [Install the Terraform module](#2-install-the-terraform-module).
2. Remove `fastly_api_token` from the module block.
3. Remove `kv_store_enabled` and `kv_store_prefix` from the module block if you set them. They had no effect since v1.1.0. If you're still on v1.0.x with `kv_store_enabled = true`, see [Upgrading from v1.0.x with the KV store](#upgrading-from-v10x-with-the-kv-store) first.
4. Remove `download_asset` from the module block if you set it, with any value. If it was `false`, pass your package with `custom_package = { filename = "PATH_TO_YOUR_PACKAGE" }` instead.
5. If you set `asset_version`, use `"latest"` or a v0.4.x release tag. Other values are rejected.
6. If you haven't set `region` yet, set it to the region of your Fingerprint workspace: `us`, `eu`, or `ap`. Without it, the integration keeps the deprecated regional backends and sends JavaScript agent requests without a `region` parameter to the US API, where requests for EU and AP workspaces get rejected.
7. Set `version = "~> 2.0"` in the module block.
8. Run `terraform init`, then `terraform plan`. You don't need `-upgrade`: changing `version` is enough, and `-upgrade` would also update every other provider in your configuration.

The plan:

* Destroys `module.fingerprint_fastly_compute_integration.module.compute_asset[0].null_resource.download_asset`, which only ran the v1 download script. It doesn't exist in Fastly.
* Creates `module.fingerprint_fastly_compute_integration.module.compute_asset[0].terraform_data.download`, which downloads the package.
* Updates the Fastly service: it uploads the newest v0.4.x package and activates a new service version. v1 showed this package change on every plan. After the upgrade, the plan has no changes.
* If you added `region`: adds a `fingerprint` backend for your region and removes the three regional backends.
* If you set `agent_script_download_path` or `get_result_path`: updates the Config Store in place (`force_destroy` becomes `true`). This lets a later apply delete the store when you remove both paths. Apply the upgrade before you remove them.

If `download_asset` was `true` (the default), you can delete the `assets` folder that v1 created in your project. If it was `false`, keep the package that `custom_package` points to.

### Upgrading from v1.0.x with the KV store

v1.1.0 removed the KV store, the CDN backend, and the `fpjs_cdn_url` and `kv_store_save_plugin_enabled` variables. Remove those variables from the module block when you set `version = "~> 1.1"`.

Update the Compute package first, while you're still on v1.0.x. v1.0.x downloads the package only once, so your service can still run a package older than v0.4.0. Those packages download the JavaScript agent v3 through the CDN backend, so the agent download fails after v1.1.0 removes it. If the module downloads the package (the default), download the newest package first, then deploy it with a second apply:

```shell
terraform apply \
  -target='module.fingerprint_fastly_compute_integration.module.compute_asset[0].null_resource.download_asset' \
  -replace='module.fingerprint_fastly_compute_integration.module.compute_asset[0].null_resource.download_asset'
terraform apply
```

Run them separately: v1.0.x reads the package hash during the plan, and the service doesn't wait for the download, so one apply can deploy the old package.

If you set `download_asset = false`, replace the package in the `assets` folder with a v0.4.x release and run `terraform apply`.

With `kv_store_enabled = true`, a plain `terraform apply` after you set `version = "~> 1.1"` fails: Terraform deletes the KV store before it unlinks it from the service, and Fastly answers `409 store still linked to active services`. Nothing changes in Fastly. Update the service first, then apply the rest:

```shell
terraform apply \
  -target=module.fingerprint_fastly_compute_integration.fastly_service_compute.fingerprint_integration \
  -target=module.fingerprint_fastly_compute_integration.fastly_configstore.integration_config_store \
  -target=module.fingerprint_fastly_compute_integration.fastly_configstore_entries.integration_config_store_entries
terraform apply
```

The two Config Store targets are needed because v1.1.0 moves them to new addresses. If the KV store has entries, the second apply fails with `cannot delete KV Store, it is not empty`: delete the entries in the Fastly web interface and run `terraform apply` again. Do this on v1.1.x, then upgrade to v2.

## Removing the integration

Delete the module block and run `terraform apply`. Terraform deletes the Fastly service, its Secret Store with `PROXY_SECRET`, and its Config Store. Keep the `fastly` provider block until the apply is done. If the configuration contains only this integration, `terraform destroy` does the same. Don't run it on a larger configuration: it deletes every resource in it.

With `force_destroy = false`, Fastly refuses to delete the active service (`Cannot delete service with active version`), and nothing is deleted.

## More resources

- [Documentation](https://docs.fingerprint.com/docs/fastly-compute-proxy-integration)

## License

This project is licensed under the MIT license. See the [LICENSE](/LICENSE) file for more info.

