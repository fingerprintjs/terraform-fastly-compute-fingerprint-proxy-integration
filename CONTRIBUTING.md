# Contributing to Fingerprint Fastly Compute Integration Terraform Module

## Working with code

This repository uses [pnpm](https://pnpm.io/) for tooling, such as changesets. The exact pnpm version and its SHA-512 hash are pinned in the `packageManager` field of `package.json`. Use [Corepack](https://github.com/nodejs/corepack) so you always run that version, verified against the hash:

```shell
corepack enable
pnpm install
```

For proposing changes, use the standard [pull request approach](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/proposing-changes-to-your-work-with-pull-requests/creating-a-pull-request). It's recommended to discuss fixes or new functionality in the Issues, first.

* The `main` branch is locked for the push action. Create your pull requests into `main`. The code in `main` must always pass the tests.
* Add a [changeset](https://github.com/changesets/changesets) to every pull request with a change users will notice (`pnpm exec changeset`).

### Code style

Consistent code formatting is enforced by [TFLint](https://github.com/terraform-linters/tflint) and [Prettier](https://prettier.io/).

### Security scans

We are using [Trivy](https://aquasecurity.github.io/trivy/v0.47/tutorials/misconfiguration/terraform/) to do security scans for us.

### Commit style

You are required to follow [conventional commits](https://www.conventionalcommits.org) rules.

### How to test

Run `terraform test` in the repository root and in `modules/download_asset`. The tests use mocks, so they need no Fastly or GitHub access, but they need Terraform 1.7 or later: older versions print "No tests defined" and pass without running anything.

### How to release a new version

When a pull request with changesets is merged into `main`, the release workflow opens a "Release [changeset]" pull request. Merging it publishes the release. While `.changeset/pre.json` exists, releases are release candidates, for example `3.0.0-rc.1`.

## How to test without DNS and TLS Setup

To test terraform module on your Fastly Compute service, you can use Fastly subdomain `.edgecompute.app`. See example below:

```terraform
module "fingerprint_fastly_compute_integration" {
  # ...
  integration_domain = "my-test-subdomain.edgecompute.app" # <- Use subdomain here
}
```

## How test using Fingerprint Staging Environment

To test terraform module using Fingerprint's staging environment, you can alter origins like this:

```terraform
module "fingerprint_fastly_compute_integration" {
  # ...
  fpjs_backend_url = "api.stage.fpjs.sh" # <- Update origin here
}
```

## Using Release Candidates

To use a release candidate version of the module, specify it explicitly in the version field:

```terraform
module "fingerprint_fastly_compute_integration" {
   source  = "fingerprintjs/compute-fingerprint-proxy-integration/fastly"
   version = "1.0.0-rc.1"
   # Other module inputs
}
```

Alternatively, you can point directly to the GitHub repository and use a branch (e.g., `rc`) via the ref parameter.
This ensures you're always using the latest commit from that branch:

```terraform
module "fingerprint_fastly_compute_integration" {
   source = "github.com/fingerprintjs/terraform-fastly-compute-fingerprint-proxy-integration?ref=rc"
   # Other module inputs
}
```
