# Awesome Custom Cops

Copy-pasteable **RuboCop custom cop recipes** (`cop.rb` + `cop_spec.rb` + docs) distilled from real-world Ruby and Rails codebases—no gem lock-in, tested against RuboCop in CI.

Most high-value custom cops live inside private company repositories or are scattered across engineering blog posts. This repository gives you a place to **share anonymized recipes** (no public repo required) and **copy individual cops directly into your project** to tailor them to your team's conventions.

---

## How to Use a Recipe

Every recipe under [`recipes/`](recipes/) is self-contained:

```text
recipes/<category>/<recipe_name>/
├── README.md     # Why it exists, bad/good examples, .rubocop.yml snippet
├── cop.rb        # Standalone RuboCop::Cop::Base subclass you own and customize
└── cop_spec.rb   # Runnable RSpec verifying offenses and edge cases
```

1. Pick a recipe from the catalog below.
2. Copy `cop.rb` into your app (for example, `lib/rubocop/cop/custom/<name>.rb`).
3. Require and scope it in `.rubocop.yml`, then customize `MSG`, `Include`, or the AST matcher for your codebase.

---

## Recipe Catalog

### [Database & Migrations](recipes/database/)
| Recipe | What it prevents | Files |
|---|---|---|
| [Avoid `destroy_all`](recipes/database/avoid_destroy_all/) | Per-row `DELETE` queries and memory spikes from `destroy_all` | [`cop.rb`](recipes/database/avoid_destroy_all/cop.rb) · [`spec`](recipes/database/avoid_destroy_all/cop_spec.rb) |
| [Avoid `dependent: :destroy`](recipes/database/avoid_dependent_destroy/) | Recursive Ruby-level cascading deletes on associations | [`cop.rb`](recipes/database/avoid_dependent_destroy/cop.rb) · [`spec`](recipes/database/avoid_dependent_destroy/cop_spec.rb) |

### [Background Jobs](recipes/background_jobs/)
| Recipe | What it prevents | Files |
|---|---|---|
| [No Keyword Args in Sidekiq Worker](recipes/background_jobs/no_keyword_args_in_sidekiq_worker/) | Runtime `ArgumentError` after Sidekiq JSON argument serialization | [`cop.rb`](recipes/background_jobs/no_keyword_args_in_sidekiq_worker/cop.rb) · [`spec`](recipes/background_jobs/no_keyword_args_in_sidekiq_worker/cop_spec.rb) |

### [Security & Safety](recipes/security/)
| Recipe | What it prevents | Files |
|---|---|---|
| [No TLS Verification Bypass](recipes/security/no_tls_verification_bypass/) | Shipping `OpenSSL::SSL::VERIFY_NONE` or `verify: false` to production | [`cop.rb`](recipes/security/no_tls_verification_bypass/cop.rb) · [`spec`](recipes/security/no_tls_verification_bypass/cop_spec.rb) |

### [Testing](recipes/testing/)
| Recipe | What it prevents | Files |
|---|---|---|
| [No FactoryBot in Migration Specs](recipes/testing/no_factory_bot_in_migration_specs/) | Historical migration specs breaking as ActiveRecord models evolve | [`cop.rb`](recipes/testing/no_factory_bot_in_migration_specs/cop.rb) · [`spec`](recipes/testing/no_factory_bot_in_migration_specs/cop_spec.rb) |

---

## Real-World Cop Repositories

Open-source repositories worth browsing for additional custom cop inspiration:

- [gitlab-org/gitlab (`rubocop/cop/`)](https://gitlab.com/gitlab-org/gitlab/-/tree/master/rubocop/cop) & [gitlab-styles](https://gitlab.com/gitlab-org/ruby/gems/gitlab-styles) — Large-scale Rails, PostgreSQL migration safety, Sidekiq, and RSpec rules.
- [github/rubocop-github](https://github.com/github/rubocop-github) — Static view/controller render checks and security rules.
- [discourse/rubocop-discourse](https://github.com/discourse/rubocop-discourse) — Migration safety, thread safety, TLS verification, and plugin conventions.
- [instructure/canvas-lms (`gems/rubocop-canvas`)](https://github.com/instructure/canvas-lms/tree/master/gems/rubocop-canvas) — Internal custom cops inside a large Rails monolith.
- [rubyatscale/rubocop-packs](https://github.com/rubyatscale/rubocop-packs) — Modular monolith boundary enforcement.
- [Shopify/rubocop-sorbet](https://github.com/Shopify/rubocop-sorbet) — Gradual typing guardrails for Sorbet.
- [andyw8/rubocop-view_component](https://github.com/andyw8/rubocop-view_component) — Best practices for ViewComponent.
- [jeromedalbert/rubocop-obsession](https://github.com/jeromedalbert/rubocop-obsession) — Opinionated readability and method ordering cops.

## Guides & Tooling

- [RuboCop Development Guide](https://docs.rubocop.org/rubocop/development.html) — Official guide to authoring custom cops, specs, and autocorrections.
- [RuboCop Plugins](https://docs.rubocop.org/rubocop/plugins.html) & [Plugin Migration Guide](https://docs.rubocop.org/rubocop/plugin_migration_guide.html) — Packaging custom cops with RuboCop's modern plugin architecture (`lint_roller`).
- [RuboCop AST NodePattern Docs](https://docs.rubocop.org/rubocop-ast/node_pattern.html) — Reference for writing `def_node_matcher` AST patterns.
- [rubocop-extension-generator](https://github.com/rubocop/rubocop-extension-generator) — Official CLI scaffold for standalone custom cop gems.
- [Thoughtbot: RuboCop: Custom Cops for Custom Needs](https://thoughtbot.com/blog/rubocop-custom-cops-for-custom-needs) — Checking domain invariants (such as feature flags) with custom cops.
- [ANDPAD Tech Blog: Custom Cop Creation Guide (AutoCorrect: contextual)](https://tech.andpad.co.jp/entry/2024/12/03/100000) `[JP]` — Practical guide covering AST matching and contextual autocorrect.
- [Money Forward Engineers' Blog: Creating Custom Rules in RuboCop](https://moneyforward-dev.jp/entry/2021/09/02/rubocop/) `[JP]` — Walkthrough for introducing project-specific cops in production.

---

## Running Specs Locally

```bash
bundle install
bundle exec rspec
```

## Contributing

Have a custom cop that saved your team in a **private repository**, or spotted a great pattern in a **tech blog**? You can submit a clean, anonymized recipe directly—see [CONTRIBUTING.md](CONTRIBUTING.md).
