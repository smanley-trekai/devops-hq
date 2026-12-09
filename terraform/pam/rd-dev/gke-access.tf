# DOKB-1026. The entitlement grants this role for GKE DNS endpoint access.
resource "google_project_iam_custom_role" "gke_dns_connector" {
  project     = local.project_id
  role_id     = "rdDevGkeDnsConnector"
  title       = "RD Dev GKE DNS Connector"
  description = "Read GKE cluster connection details and connect to the DNS endpoint."
  permissions = [
    "container.clusters.connect",
    "container.clusters.get",
  ]
}

resource "google_privileged_access_manager_entitlement" "argocd_operator" {
  depends_on = [google_project_service.pam_api]

  entitlement_id       = local.argocd_operator_entitlement.entitlement_id
  parent               = "projects/${local.project_id}"
  location             = "global"
  max_request_duration = "${local.argocd_operator_entitlement.max_duration_seconds}s"

  eligible_users {
    principals = local.argocd_operator_entitlement.eligible_principals
  }

  privileged_access {
    gcp_iam_access {
      resource      = "//cloudresourcemanager.googleapis.com/projects/${local.project_id}"
      resource_type = "cloudresourcemanager.googleapis.com/Project"

      role_bindings {
        role                 = google_project_iam_custom_role.gke_dns_connector.name
        condition_expression = "resource.type == 'container.googleapis.com/Cluster' && resource.name == ${jsonencode(local.argocd_operator_entitlement.cluster_resource)}"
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
          principals = local.argocd_operator_entitlement.approver_principals
        }
      }
    }
  }

  lifecycle {
    prevent_destroy = true
  }
}
