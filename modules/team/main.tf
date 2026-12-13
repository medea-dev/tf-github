resource "github_team" "self" {
  name        = var.team_name
  description = try(var.team_data.description, null)
  privacy     = try(var.team_data.privacy, "closed")
}

output "team_id" {
  value = github_team.self.id
}

output "team_slug" {
  value = github_team.self.slug
}
