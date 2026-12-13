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
