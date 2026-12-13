# One-off adoption of the `main` rulesets safe-settings created, so the first
# apply takes them over instead of creating duplicates. Delete after it lands.
# pki-ops has none yet and gets a fresh one.
locals {
  safe_settings_rulesets = {
    ".github"       = 29149413
    "branding"      = 29360294
    "medea.systems" = 29360293
    "rfd"           = 29149412
    "tf-cloudflare" = 29423568
    "tf-github"     = 29431812
  }
}

import {
  for_each = local.safe_settings_rulesets
  to       = module.repos[each.key].github_repository_ruleset.rulesets["main"]
  id       = "${each.key}:${each.value}"
}

# One-off adoption of labels that already exist, from scripts/snapshot-labels.sh.
# Only labels the config manages are imported; the rest stay unmanaged. Repos
# missing from the snapshot (made after it ran) just get their labels created.
locals {
  existing_labels = jsondecode(file("${path.module}/existing-labels.json"))

  label_imports = merge([
    for repo, names in local.existing_labels : {
      for name in setintersection(names, keys(try(local.repo_labels[repo], {}))) :
      "${repo}:${name}" => { repo = repo, name = name }
    }
  ]...)
}

import {
  for_each = local.label_imports
  to       = module.repos[each.value.repo].github_issue_label.standard[each.value.name]
  id       = each.key
}
