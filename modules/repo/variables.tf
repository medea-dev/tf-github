variable "repo_name" {
  description = "The name of the repo"
  type        = string
}

variable "repo_data" {
  description = "The data for the repo"
  type = object({
    description = optional(string)
    owner       = optional(string)
    visibility  = optional(string, "public")
    topics      = optional(list(string), [])

    features = optional(object({
      issues      = optional(bool, true)
      discussions = optional(bool, false)
      projects    = optional(bool, true)
      wiki        = optional(bool, true)
      }), {
      issues      = true
      discussions = false
      projects    = true
      wiki        = true
    })

    merge_options = optional(object({
      allow_merge_commit = optional(bool, false)
      allow_squash_merge = optional(bool, true)
      allow_rebase_merge = optional(bool, false)
      allow_auto_merge   = optional(bool, false)
      }), {
      allow_merge_commit = true
      allow_squash_merge = true
      allow_rebase_merge = true
      allow_auto_merge   = true
    })
  })
}

variable "teams" {
  description = "The teams that have access to the repo (name -> id)"
  type        = map(string)
  default     = {}
}

variable "rulesets" {
  description = "Fully merged rulesets for the repo (name -> ruleset), as built in the root main.tf"
  type        = any
  default     = {}

  # `any` so a rule can be a bool or an object, but that also means a typo'd
  # rule type would be silently ignored by main.tf. Fail loudly instead.
  validation {
    condition = alltrue([
      for ruleset in values(var.rulesets) : alltrue([
        for type in keys(try(ruleset.rules, {})) : contains([
          "creation", "update", "deletion", "non_fast_forward",
          "required_linear_history", "required_signatures",
          "pull_request", "required_status_checks", "merge_queue",
        ], type)
      ])
    ])
    error_message = "Unsupported rule type in rulesets; add it to modules/repo/main.tf before using it."
  }
}

variable "labels" {
  description = "Fully merged labels for the repo (name -> label), as built in the root main.tf"
  type = map(object({
    color       = string
    description = optional(string)
  }))
  default = {}
}
