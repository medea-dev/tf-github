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

  # org-wide base layer; see the header of config/defaults.yaml for the rules
  defaults      = yamldecode(file("${path.module}/config/defaults.yaml"))
  base_rulesets = try(local.defaults.rulesets, {})

  ruleset_overrides = {
    for repo, data in local.all_repos : repo => merge(
      { for name, ruleset in local.defaults.soft_fork_rulesets : name => ruleset if try(data.soft_fork, false) },
      try(data.rulesets, {})
    )
  }

  # pair each repo's ruleset overrides with the base ruleset of the same name.
  # `over` is null when the repo sets `<name>: null`, which opts it out.
  ruleset_layers = {
    for repo, overrides in local.ruleset_overrides : repo => {
      for name in setunion(keys(local.base_rulesets), keys(overrides)) : name => {
        base = try(local.base_rulesets[name], {})
        over = try(overrides[name], {})
      }
    }
  }

  # try(merge(...), v) rather than a conditional: a bool rule and an object rule
  # don't unify, and try() doesn't need them to.
  repo_rulesets = {
    for repo, layers in local.ruleset_layers : repo => {
      for name, l in layers : name => merge(l.base, l.over, {
        bypass_actors = {
          for key, actor in merge(try(l.base.bypass_actors, {}), try(l.over.bypass_actors, {})) :
          key => actor if actor != null
        }
        rules = {
          for type, rule in merge(try(l.base.rules, {}), try(l.over.rules, {})) :
          type => try(merge(l.base.rules[type], rule), rule)
          if rule != null && rule != false
        }
      }) if l.over != null
    }
  }

  # labels merge by name, each label's fields one level deep; null drops it
  base_labels = try(local.defaults.labels, {})
  repo_labels = {
    for repo, data in local.all_repos : repo => {
      for name, label in merge(local.base_labels, try(data.labels, {})) :
      name => merge(try(local.base_labels[name], {}), label)
      if label != null
    }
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
  rulesets  = local.repo_rulesets[each.key]
  labels    = local.repo_labels[each.key]

  teams = {
    for team_name, team in module.teams :
    team_name => team.team_id
  }
}
