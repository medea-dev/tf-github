resource "github_issue_label" "standard" {
  for_each = var.labels

  repository = github_repository.self.name

  name        = each.key
  color       = each.value.color
  description = each.value.description
}
