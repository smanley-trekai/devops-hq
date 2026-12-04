# Workstation project PAM access

**Applied and verified AVAILABLE on all three projects, 2026-12-04 at 11:11:25 UTC.** The [workstations root](../../../terraform/pam/workstations/) defines three independently requestable entitlements. Each grant lasts up to two hours. The sole eligible requester is `user:contractor-amplifi-jsilva@trekai.org`. Either `smanley@trekai.org` or `pmossman@trekai.org` can supply the one required approval. As in the QA desktop root, both requester and approver provide a justification.

| Project | Entitlement to request | Roles during an active grant |
|---|---|---|
| `trekai-ws-net-host-452018` | `pam-ws-net-host-network-admin` | `roles/reader`, `roles/compute.networkAdmin`, `roles/compute.securityAdmin`, `roles/dns.admin` |
| `trekai-ws-app-mgmt-452018` | `pam-ws-app-mgmt-reader` | `roles/reader` |
| `trekai-452018` | `pam-ws-tfstate-object-user` | `roles/storage.objectUser`, restricted to the workstation state bucket and its objects |

Google PAM supports Reader and excludes legacy Viewer. The requester confirmed Reader for both projects. [Google PAM entitlement guidance](https://docs.cloud.google.com/iam/docs/pam-create-entitlements)

## State and lock access

The storage entitlement applies this condition to the Object User binding on `trekai-452018`.

```cel
resource.name == 'projects/_/buckets/trekai-452018-org-ws-tfstate' ||
resource.name.startsWith('projects/_/buckets/trekai-452018-org-ws-tfstate/objects/')
```

The equality allows bucket-scoped object listing. The object prefix covers every state and lock object in that exact bucket, including lock creation and deletion. The slash boundary excludes similarly named buckets. This scope covers all workstation roots sharing the bucket. [Cloud Storage IAM conditions](https://docs.cloud.google.com/storage/docs/access-control/iam)

## Review and verification

This root keeps its administrative state in `gs://devops-hq-bucket/pam/workstations` (default workspace). The contractor requests access to the workload state bucket shown above. Review [access-policy.tf](../../../terraform/pam/workstations/access-policy.tf) for project IDs, roles, principals and the condition.

1. Before a live plan, confirm the operator, quota project, target project identities, state bucket ownership, PAM API and service-agent setup, role grantability and the absence of entitlement or backend ownership conflicts. Check for authoritative IAM policies that could overwrite PAM grants.
2. With scoped authorization, initialize the reviewed backend and inspect a full saved plan with locking enabled. Expect three entitlement creates and zero updates or deletes. Obtain review and authorization for that exact plan before apply.
3. After an authorized apply, read back all three entitlements. Verify `AVAILABLE`, the parent and target project, role sets, exact storage condition, sole requester, `7200s`, both justifications and one approval from either named user.
4. Jeferson requests the grants needed for the task in their respective projects and waits for each to become active. Verify the intended reads and administrative access, then exercise state and lock I/O with a disposable test prefix in the named bucket. Verify expiry using Jeferson’s identity and account for any separate IAM grants.

## Applied plan

The locked, full plan contains **three entitlement creates, zero updates and zero deletes**. The saved plan matches the project targets and roles in the table above, including the exact state-bucket condition, sole requester, two-hour limit, both justifications and either approver. The user approved this exact plan. Terraform created all three entitlements, and direct PAM read-back confirmed every setting at 11:11:25 UTC.

The consumed private plan is at `/private/tmp/devops-hq-ws-pam-plan.lDnJH7bp/saved-90rca_vp/workstations.tfplan`. Its SHA-256 is `95debb112faedbbb56711accb5c3bae5f4f0197600ec57e19a1d626e0c1cb069`. The adjacent `receipt.json` records the source and provider override hashes, operator identity, backend and plan time.

## Change record

| Date | Decision and scope | Verification and follow-up |
|---|---|---|
| 2026-12-04 | User approved the exact three-create plan under their review. The documented impersonated Terraform service account applied it once with state locking in the default workspace. | Apply exited 0 at 11:11:22 UTC with three additions, zero updates and zero deletions. Separate live reads at 11:11:25 UTC verified all three entitlements AVAILABLE and confirmed the project targets, role sets, storage condition, sole requester, duration and approval controls. No independent reviewer was recorded. No grants were requested. Requester access, lock I/O and expiry tests remain pending. |
| 2026-12-04 | User authorized enabling the PAM API in the network-host and app-management projects and resuming planning. Used the documented admin-to-service-account identity and quota project. | Enabled the two APIs through Service Usage and verified both. All three projects passed PAM onboarding and entitlement-name checks. Confirmed role grantability, workload bucket ownership, organization PAM agent and backend checks. Initialized the dedicated GCS backend and saved the verified three-create plan at 11:04 UTC. Exact-plan apply approval and live verification remain pending. |
| 2026-12-04 | User completed reauthentication. Resumed the approved preflight as the documented impersonated Terraform service account using quota project `trekai-452018`. | All three projects were active in the expected organization. Requested roles were grantable. Confirmed workload bucket ownership, organization PAM agent binding, administrative bucket ownership, backend permissions and empty `pam/workstations/` prefix. PAM onboarding passed and the proposed entitlement name was available in `trekai-452018`. Onboarding returned HTTP 403 `SERVICE_DISABLED` in both `trekai-ws-net-host-452018` and `trekai-ws-app-mgmt-452018`. API enablement on those two projects needs authorization. Resume preflight and planning afterward. No backend initialization, saved plan or apply ran. |
| 2026-12-04 | User authorized live prerequisite checks, initialization of the dedicated backend and a saved plan for review. Selected the documented PAM operator path from the hub-staging root, with quota project `trekai-452018`. | Local gcloud confirmed `smanley-adm@trekai.org` as active. Google required human reauthentication before issuing a token for `terraform-org-admin@trekai-452018.iam.gserviceaccount.com`. Stopped before project or bucket reads. Backend initialization, saved plan and apply remain pending. |
| 2026-12-04 | User requested workstation PAM for Jeferson and confirmed Reader on both projects and exact bucket scope including locks. Prepared local Terraform under a dedicated PAM state prefix. | Live operator, project prerequisites, backend ownership, deployment and requester lifecycle verification are pending. |

Local verification passed with Terraform 1.17.1 and the locked Google provider 7.22.0 from the existing provider mirror. Backend-disabled initialization, provider schema validation and formatting across `terraform/` passed. A local policy check confirmed the three role sets, principals and duration, and checked the condition against the bucket, a state object, a lock object and two similarly named out-of-scope resources. Repository-wide formatting also reported six pre-existing differences under the ignored `review/` snapshot. No cloud identity or live backend was used.
