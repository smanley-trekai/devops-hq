# These CLI lookups are evaluated on the project. Instance get and OS Login
# are supplied separately by the VM-conditioned OS Admin Login binding.
resource "google_project_iam_custom_role" "qa_ssh_discovery" {
  project     = local.qa_project_id
  role_id     = "qaDesktopSshDiscovery"
  title       = "QA Desktop SSH Discovery"
  description = "Project and instance-list lookups used by gcloud compute ssh through IAP."
  permissions = [
    "compute.instances.list",
    "compute.projects.get",
  ]
}

resource "google_privileged_access_manager_entitlement" "qa_desktop_ssh_admin" {
  parent               = "projects/${local.qa_project_id}"
  location             = "global"
  entitlement_id       = local.qa_ssh_admin.entitlement_id
  max_request_duration = "${local.qa_ssh_admin.max_duration_seconds}s"

  eligible_users {
    principals = local.qa_ssh_admin.eligible_principals
  }

  privileged_access {
    gcp_iam_access {
      resource      = "//cloudresourcemanager.googleapis.com/projects/${local.qa_project_id}"
      resource_type = "cloudresourcemanager.googleapis.com/Project"

      role_bindings {
        role                 = "roles/compute.osAdminLogin"
        condition_expression = local.qa_ssh_admin.os_login_condition
      }

      role_bindings {
        role                 = "roles/iap.tunnelResourceAccessor"
        condition_expression = local.qa_ssh_admin.tunnel_condition
      }

      role_bindings {
        role = google_project_iam_custom_role.qa_ssh_discovery.name
      }
    }
  }

  requester_justification_config {
    unstructured {}
  }

  approval_workflow {
    manual_approvals {
      require_approver_justification = true
      steps {
        approvals_needed = 1
        approvers {
          principals = local.qa_ssh_admin.approver_principals
        }
      }
    }
  }

  lifecycle {
    prevent_destroy = true
  }
}
