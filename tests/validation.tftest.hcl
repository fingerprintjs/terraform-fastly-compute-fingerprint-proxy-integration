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

run "empty_service_id_is_rejected" {
  command = plan
  variables {
    service_id = ""
  }
  expect_failures = [var.service_id]
}

run "domain_with_scheme_is_rejected" {
  command = plan
  variables {
    integration_domain = "https://metrics.example.com"
  }
  expect_failures = [var.integration_domain]
}

run "wildcard_domain_is_accepted" {
  command = plan
  variables {
    integration_domain = "*.example.com"
  }
}

run "backend_url_with_scheme_is_rejected" {
  command = plan
  variables {
    fpjs_backend_url = "https://api.fpjs.io"
  }
  expect_failures = [var.fpjs_backend_url]
}

run "backend_url_wildcard_is_rejected" {
  command = plan
  variables {
    fpjs_backend_url = "*.fpjs.io"
  }
  expect_failures = [var.fpjs_backend_url]
}

run "integration_name_accepts_underscores" {
  command = plan
  variables {
    integration_name = "fp_proxy-1"
  }
}
