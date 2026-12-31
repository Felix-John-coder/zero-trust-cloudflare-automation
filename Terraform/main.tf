locals {
  employees = yamldecode(file("${path.module}/users.yml")).employees

  active_emails = sort(distinct([
    for e in local.employees : lower(trimspace(e.email))
    if e.status == "active" && contains(e.groups, var.access_group_name)
  ]))

  group_emails = length(local.active_emails) > 0 ? local.active_emails : ["nobody@example.invalid"]
}

resource "cloudflare_zero_trust_access_group" "employees" {
  account_id = var.cloudflare_account_id
  name       = var.access_group_name

  include = [for address in local.group_emails : { email = { email = address } }]

  lifecycle {
    precondition {
      condition     = alltrue([for e in local.employees : contains(["active", "offboarded"], e.status)])
      error_message = "Every employee status in users.yaml must be active or offboarded."
    }
  }
}