terraform {
  required_version = "= 1.17.1"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "= 7.22.0"
    }
  }

  backend "gcs" {
    bucket = "devops-hq-bucket"
    prefix = "pam/workstations"
  }
}

# Each entitlement specifies its project. Select operator and quota at execution.
provider "google" {}
