locals {
  merge_options = var.repo_data.soft_fork ? {
    allow_merge_commit = false
    allow_squash_merge = false
    allow_rebase_merge = true
    allow_auto_merge   = false
  } : var.repo_data.merge_options
}

resource "github_repository" "self" {
  name        = var.repo_name
  description = var.repo_data.description
  visibility  = var.repo_data.visibility

  has_issues      = var.repo_data.features.issues
  has_discussions = var.repo_data.features.discussions
  has_projects    = var.repo_data.features.projects
  has_wiki        = var.repo_data.features.wiki

  allow_merge_commit = local.merge_options.allow_merge_commit
  allow_rebase_merge = local.merge_options.allow_rebase_merge
  allow_auto_merge   = local.merge_options.allow_auto_merge

  allow_squash_merge          = local.merge_options.allow_squash_merge
  squash_merge_commit_title   = local.merge_options.allow_squash_merge ? "PR_TITLE" : null
  squash_merge_commit_message = local.merge_options.allow_squash_merge ? "PR_BODY" : null

  auto_init = false

  topics = var.repo_data.topics
}

resource "github_actions_repository_permissions" "self" {
  count = var.repo_data.soft_fork || var.repo_data.actions_enabled != null ? 1 : 0

  repository      = github_repository.self.name
  enabled         = var.repo_data.actions_enabled == true
  allowed_actions = var.repo_data.actions_enabled == true ? "all" : null
}

resource "github_branch_default" "self" {
  count = var.repo_data.default_branch == null ? 0 : 1

  repository = github_repository.self.name
  branch     = var.repo_data.default_branch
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

resource "github_repository_ruleset" "rulesets" {
  for_each = var.rulesets

  repository  = github_repository.self.name
  name        = each.key
  target      = try(each.value.target, "branch")
  enforcement = try(each.value.enforcement, "active")

  dynamic "conditions" {
    for_each = can(each.value.conditions) ? [each.value.conditions] : []
    content {
      ref_name {
        include = try(conditions.value.ref_name.include, [])
        exclude = try(conditions.value.ref_name.exclude, [])
      }
    }
  }

  dynamic "bypass_actors" {
    for_each = try(each.value.bypass_actors, {})
    content {
      actor_id    = try(bypass_actors.value.actor_id, null)
      actor_type  = bypass_actors.value.actor_type
      bypass_mode = try(bypass_actors.value.bypass_mode, "always")
    }
  }

  rules {
    creation                = try(each.value.rules.creation, null)
    update                  = try(each.value.rules.update, null)
    deletion                = try(each.value.rules.deletion, null)
    non_fast_forward        = try(each.value.rules.non_fast_forward, null)
    required_linear_history = try(each.value.rules.required_linear_history, null)
    required_signatures     = try(each.value.rules.required_signatures, null)

    dynamic "pull_request" {
      for_each = can(each.value.rules.pull_request) ? [each.value.rules.pull_request] : []
      content {
        allowed_merge_methods             = try(pull_request.value.allowed_merge_methods, null)
        dismiss_stale_reviews_on_push     = try(pull_request.value.dismiss_stale_reviews_on_push, null)
        require_code_owner_review         = try(pull_request.value.require_code_owner_review, null)
        require_last_push_approval        = try(pull_request.value.require_last_push_approval, null)
        required_approving_review_count   = try(pull_request.value.required_approving_review_count, null)
        required_review_thread_resolution = try(pull_request.value.required_review_thread_resolution, null)
      }
    }

    dynamic "required_status_checks" {
      for_each = can(each.value.rules.required_status_checks) ? [each.value.rules.required_status_checks] : []
      content {
        strict_required_status_checks_policy = try(required_status_checks.value.strict_required_status_checks_policy, null)
        do_not_enforce_on_create             = try(required_status_checks.value.do_not_enforce_on_create, null)

        dynamic "required_check" {
          for_each = try(required_status_checks.value.required_check, [])
          content {
            context        = required_check.value.context
            integration_id = try(required_check.value.integration_id, null)
          }
        }
      }
    }

    dynamic "merge_queue" {
      for_each = can(each.value.rules.merge_queue) ? [each.value.rules.merge_queue] : []
      content {
        check_response_timeout_minutes    = try(merge_queue.value.check_response_timeout_minutes, null)
        grouping_strategy                 = try(merge_queue.value.grouping_strategy, null)
        max_entries_to_build              = try(merge_queue.value.max_entries_to_build, null)
        max_entries_to_merge              = try(merge_queue.value.max_entries_to_merge, null)
        merge_method                      = try(merge_queue.value.merge_method, null)
        min_entries_to_merge              = try(merge_queue.value.min_entries_to_merge, null)
        min_entries_to_merge_wait_minutes = try(merge_queue.value.min_entries_to_merge_wait_minutes, null)
      }
    }
  }
}
