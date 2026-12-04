locals {
  max_request_duration = "7200s"
  eligible_principals  = ["user:contractor-amplifi-jsilva@trekai.org"]
  approver_principals = [
    "user:smanley@trekai.org",
    "user:pmossman@trekai.org",
  ]

  state_bucket_resource = "projects/_/buckets/trekai-452018-org-ws-tfstate"
  # Listing is checked on the bucket. State and lock I/O are checked on objects.
  state_bucket_condition = "resource.name == '${local.state_bucket_resource}' || resource.name.startsWith('${local.state_bucket_resource}/objects/')"

  # Keys are project IDs. Each role maps to its additional IAM condition, if any.
  entitlements = {
    trekai-ws-net-host-452018 = {
      entitlement_id = "pam-ws-net-host-network-admin"
      roles = {
        "roles/compute.networkAdmin"  = null
        "roles/compute.securityAdmin" = null
        "roles/dns.admin"             = null
        "roles/reader"                = null
      }
    }
    trekai-ws-app-mgmt-452018 = {
      entitlement_id = "pam-ws-app-mgmt-reader"
      roles = {
        "roles/reader" = null
      }
    }
    trekai-452018 = {
      entitlement_id = "pam-ws-tfstate-object-user"
      roles = {
        "roles/storage.objectUser" = local.state_bucket_condition
      }
    }
  }
}
