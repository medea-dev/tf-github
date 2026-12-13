locals {
  standard_labels = {
    bug            = { color = "d73a4a", description = "Something isn't working" }
    documentation  = { color = "0075ca", description = "Improvements or additions to documentation" }
    enhancement    = { color = "a2eeef", description = "New feature or request" }
    question       = { color = "d876e3", description = "Further information is requested" }
    wontfix        = { color = "ffffff", description = "This will not be worked on" }
    "do-not-merge" = { color = "ee0701", description = "Marks PR that is not (yet) in a mergeable state" }
    stale          = { color = "c5def5", description = "Marked stale by automation due to inactivity" }

    # Automation control
    "stop-updating"  = { color = "5319e7", description = "Renovate will stop updating this PR" }
    "stop-reviewing" = { color = "d4c5f9", description = "AI review will stop reviewing this PR" }

    # Semantic version types
    "type/digest" = { color = "ffec19", description = "Issue relates to a digest version bump" }
    "type/patch"  = { color = "ffec19", description = "Issue relates to a patch version bump" }
    "type/minor"  = { color = "ff9800", description = "Issue relates to a minor version bump" }
    "type/major"  = { color = "f6412d", description = "Issue relates to a major version bump" }
  }
}

resource "github_issue_label" "standard" {
  for_each = local.standard_labels

  repository = github_repository.self.name

  name        = each.key
  color       = each.value.color
  description = each.value.description
}
