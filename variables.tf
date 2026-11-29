variable "name" {
  type        = string
  description = "Caller-selected resource name; never silently truncated."
  validation {
    condition     = length(var.name) >= 2 && length(var.name) <= 64 && can(regex("^[a-zA-Z0-9][a-zA-Z0-9-]+$", var.name))
    error_message = "Use 2–64 letters, numbers, or hyphens, starting with a letter or number."
  }
}
variable "context" {
  type        = object({ resource_group_name = string, location = string, tags = map(string) })
  description = "Existing resource group placement and caller-owned tags."
  validation {
    condition     = try(var.context.tags.managed_by == "terraform" && length(var.context.tags.environment) > 0 && length(var.context.tags.repo) > 0, false)
    error_message = "Tags must include environment, managed_by=terraform, and repo."
  }
}
variable "rules" {
  type        = map(object({ priority = number, direction = string, access = string, protocol = string, destination_ports = list(string), sources = list(string), destination = string }))
  description = "Explicit rules, including a deny before Azure default inbound rules."
  validation {
    condition     = alltrue([for r in values(var.rules) : r.priority >= 100 && r.priority <= 4096 && contains(["Inbound", "Outbound"], r.direction) && contains(["Allow", "Deny"], r.access)])
    error_message = "Priorities must be 100–4096 with valid directions and access."
  }
  validation {
    condition     = length(distinct([for r in values(var.rules) : "${r.direction}/${r.priority}"])) == length(var.rules)
    error_message = "Rule priorities must be unique per direction."
  }
}
