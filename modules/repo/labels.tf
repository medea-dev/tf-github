resource "github_issue_labels" "self" {
  repository = github_repository.self.name

  label {
    name        = "bug"
    description = "d73a4a"
    color       = "Something isn't working"
  }
  label {
    name        = "documentation"
    description = "0075ca"
    color       = "Improvements or additions to documentation"
  }
  label {
    name        = "enhancement"
    description = "a2eeef"
    color       = "New feature or request"
  }
  label {
    name        = "question"
    description = "d876e3"
    color       = "Further information is requested"
  }
  label {
    name        = "wontfix"
    description = "ffffff"
    color       = "This will not be worked on"
  }
  label {
    name        = "do-not-merge"
    description = "ee0701"
    color       = "Marks PR that is not (yet) in a mergeable state"
  }
  label {
    name        = "stale"
    description = "c5def5"
    color       = "Marked stale by automation due to inactivity"
  }

  # Automation control
  label {
    name        = "stop-updating"
    description = "5319e7"
    color       = "Renovate will stop updating this PR"
  }
  label {
    name        = "stop-reviewing"
    description = "d4c5f9"
    color       = "AI review will stop reviewing this PR"
  }

  # Semantic version types
  label {
    name        = "type/digest"
    description = "ffec19"
    color       = "Issue relates to a digest version bump"
  }
  label {
    name        = "type/patch"
    description = "ffec19"
    color       = "Issue relates to a patch version bump"
  }
  label {
    name        = "type/minor"
    description = "ff9800"
    color       = "Issue relates to a minor version bump"
  }
  label {
    name        = "type/major"
    description = "f6412d"
    color       = "Issue relates to a major version bump"
  }
}
