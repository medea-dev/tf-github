variable "team_name" {
  description = "The name of the team"
  type        = string
}

variable "team_data" {
  description = "The data for the team"
  type        = object({
    description = optional(string)
    privacy     = optional(string, "closed")
    members     = optional(list(string), [])
  })
}
