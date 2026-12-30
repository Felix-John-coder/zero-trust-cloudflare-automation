# Design Doc: Cloudflare Zero Trust Access Automation for employee

**Status:** Proposed, not yet built

![Proposed architecture](Diagram/zero_trust_access_automation.png)

## Problem
Onboarding and offboarding must be handled together. The main risk is access that stays active after someone leaves.

## Proposed design
The operations team will record employee changes in `users.yaml`. GitHub Actions will validate the file, run a Terraform plan and wait for approval. Terraform will then update Cloudflare Access to match the file.

**Lifecycle:** request → record in `users.yaml` → assign groups → grant access → revoke → audit

| Onboarding will | Offboarding will |
| --- | --- |
| Assign an Access group | Remove all entitlements |
| Grant application access | Revoke active sessions using a script |
| Verify the entitlement | Verify removal through the API |

## Decisions
| Decision | Why | Trade-off |
| --- | --- | --- |
| `users.yaml` as source of truth | Free, simple, has change history | Relies on ops updating it on time |
| Terraform for Access groups and policies | Changes are repeatable and visible before applying | Needs remote state; cannot do every step alone |
| HCP Terraform for state | GitHub runners do not keep files | One more service and token |
| Approval through a GitHub environment | Nothing changes without a reviewer | Can delay urgent removal |
| No SCIM or identity provider yet | Keeps the first version small | Users are maintained by hand |

## Cloudflare features
- **Access groups:** will control who reaches each application.
- **Audit logs:** will support the run evidence. Retention on our plan needs checking.
- **Service tokens:** for machines, not employees. Not planned for this version.
- **SCIM:** deferred until an identity provider is added.

## Audit plan
Each run will record the change, approver, result, duration and logs. A failed step will alert operations.


## Success criteria
- An approved new user can open only the applications their group allows.
- An offboarded user loses their session and cannot sign in again.
- Both runs produce audit evidence.