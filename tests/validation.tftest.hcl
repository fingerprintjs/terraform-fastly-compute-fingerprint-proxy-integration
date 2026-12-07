# Offline tests for the module's input checks and outputs. Run with `terraform test` in the repository root (Terraform >= 1.7).

mock_provider "fastly" {}

override_module {
  target = module.compute_asset
  outputs = {
    filename = "downloads/fingerprintjs/fastly-compute-proxy/v0.4.2/fingerprint-fastly-compute-proxy-integration.tar.gz"
    version  = "v0.4.2"
  }
}

variables {
  integration_domain = "metrics.example.com"
  service_id         = "SU1Z0isxPaozGVKXdv0eY"
  region             = "eu"
}

run "valid_input_plans" {
  command = plan
  assert {
    condition     = output.integration_url == "https://metrics.example.com/"
    error_message = "got ${output.integration_url}"
  }
}

run "config_store_can_be_deleted_with_its_entries" {
  command = plan
  variables {
    agent_script_download_path = "agent-path"
    get_result_path            = "result-path"
  }
  assert {
    condition     = fastly_configstore.integration_config_store[0].force_destroy == true
    error_message = "the config store must be deletable while it still has entries"
  }
}
