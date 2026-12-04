resource "google_privileged_access_manager_entitlement" "workstation" {
  for_each = local.entitlements

  entitlement_id       = each.value.entitlement_id
  parent               = "projects/${each.key}"
  location             = "global"
  max_request_duration = local.max_request_duration

  eligible_users {
    principals = local.eligible_principals
  }

  privileged_access {
    gcp_iam_access {
      resource      = "//cloudresourcemanager.googleapis.com/projects/${each.key}"
      resource_type = "cloudresourcemanager.googleapis.com/Project"

      dynamic "role_bindings" {
        for_each = each.value.roles
        content {
          role                 = role_bindings.key
          condition_expression = role_bindings.value
        }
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
          principals = local.approver_principals
        }
      }
    }
  }

  lifecycle {
    prevent_destroy = true
  }
}
