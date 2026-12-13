locals {
  all_team_files = fileset("${path.module}/config/teams", "*.yaml")

  # all teams, keyed by their filename (minus .yaml)
  all_teams = {
    for team_file in local.all_team_files : trimsuffix(basename(team_file), ".yaml") =>
    yamldecode(file("${path.module}/config/teams/${team_file}"))
  }

  all_repo_files = fileset("${path.module}/config/repos", "*.yaml")

  # all teams, keyed by their filename (minus .yaml)
  all_repos = {
    for repo_file in local.all_repo_files : trimsuffix(basename(repo_file), ".yaml") =>
    yamldecode(file("${path.module}/config/repos/${repo_file}"))
  }
}

module "teams" {
  for_each = local.all_teams

  source = "./modules/team"

  team_name = each.key
  team_data = try(each.value, {})
}

module "repos" {
  for_each = local.all_repos

  source = "./modules/repo"

  repo_name = each.key
  repo_data = try(each.value, {})
}

import {
  for_each = local.all_teams
  to       = module.teams[each.key].github_team.self
  id       = each.key
}

import {
  for_each = local.all_repos
  to       = module.repos[each.key].github_repository.self
  id       = each.key
}
