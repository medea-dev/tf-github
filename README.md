# tf-github

OpenTofu IaC for our GitHub organisation.

## [RFD 5](https://github.com/medea-dev/rfd/blob/main/rfd/0005/README.adoc) soft forks

`soft_fork: true` allows only rebase merges, disables Actions by default and
blocks deletion and force-pushes on `medea/release-*`. The ruleset has no
bypass until the `medea-sync` GitHub App is available.

`medea-sync` tracks both Talos trunk and release branches. Provisioning leaves
the default branch unset. After import, `default_branch` can select an existing
branch. Set `actions_enabled: true` only once the fork's CI changes have landed.
