# DOKB-984: temporary browser access to the existing QA desktop.
# Access settings are reviewable source; they contain no credentials.
locals {
  qa_project_id       = "qa-virtual-machine"
  qa_desktop_hostname = "cap-qa-desktop-ywrfwy7rba-uc.a.run.app"

  qa_vm_resource    = "projects/${local.qa_project_id}/zones/us-central1-a/instances/instance-20261030-190831"
  qa_vm_instance_id = "6781879790066030014"
  qa_ssh_admin = {
    entitlement_id       = "pam-qa-desktop-ssh-admin"
    max_duration_seconds = 32400
    eligible_principals  = ["user:contractor-ait-harikarang@trekai.org"]
    approver_principals  = ["user:pmossman@trekai.org", "user:smanley@trekai.org"]
    os_login_condition   = "resource.type == 'compute.googleapis.com/Instance' && resource.name == ${jsonencode(local.qa_vm_resource)}"
    tunnel_condition     = "resource.type == 'iap.googleapis.com/TunnelInstance' && resource.name.endsWith('/instances/${local.qa_vm_instance_id}') && destination.port == 22"
  }

  qa_desktop_entitlement = {
    entitlement_id       = "pam-qa-desktop-web-user"
    role                 = "roles/iap.httpsResourceAccessor"
    condition_expression = "request.host == ${jsonencode(local.qa_desktop_hostname)}"
    max_duration_seconds = 28800
    eligible_principals  = ["user:contractor-ait-harikarang@trekai.org"]
    approver_principals = [
      "user:smanley@trekai.org",
      "user:pmossman@trekai.org",
    ]
  }
}
