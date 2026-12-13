resource "github_repository" "self" {
  name        = var.repo_name
  description = try(var.repo_data.description, null)
  visibility  = try(var.repo_data.visibility, "public")

  has_issues      = try(var.repo_data.features.issues, true)
  has_discussions = try(var.repo_data.features.discussions, false)
  has_projects    = try(var.repo_data.features.projects, true)
  has_wiki        = try(var.repo_data.features.wiki, true)

  allow_merge_commit = try(var.repo_data.merge_options.allow_merge_commit, false)
  allow_rebase_merge = try(var.repo_data.merge_options.allow_rebase_merge, false)
  allow_auto_merge   = try(var.repo_data.merge_options.allow_auto_merge, false)

  allow_squash_merge          = try(var.repo_data.merge_options.allow_squash_merge, true)
  squash_merge_commit_title   = "PR_TITLE"
  squash_merge_commit_message = "PR_BODY"

  auto_init = false

  topics = try(var.repo_data.topics, [])
}

resource "github_repository_collaborators" "collaborators" {
  repository = github_repository.self.name

  dynamic "team" {
    for_each = var.teams
    content {
      permission = var.repo_data.owner == team.key ? "maintain" : "push"
      team_id    = team.value
    }
  }
}
