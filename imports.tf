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
