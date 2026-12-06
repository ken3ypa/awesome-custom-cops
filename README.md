<div align="center">

# Awesome Custom Cops

**Copy-pasteable RuboCop custom cop recipes (`cop.rb` + `cop_spec.rb` + docs) distilled from real-world Ruby and Rails codebases.**

No gem lock-in · Tested against RuboCop in CI · Ready for private repos & coding agents

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Ruby 3.4+](https://img.shields.io/badge/ruby-3.4%2B-cc342d.svg)](Gemfile)
[![RuboCop 1.72+](https://img.shields.io/badge/rubocop-1.72%2B-black.svg)](Gemfile)
[![Agent Skills](https://img.shields.io/badge/agent%20skills-2%20included-2ea44f.svg)](skills/)

<p>
  <a href="#how-to-use-a-recipe">Quick Start</a> ·
  <a href="#use-with-coding-agents-agent-skills">Agent Skills</a> ·
  <a href="#recipe-catalog-16-recipes">Recipes</a> ·
  <a href="#real-world-cop-repositories">OSS Repos</a> ·
  <a href="#guides--tooling">Guides</a> ·
  <a href="CONTRIBUTING.md">Contributing</a>
</p>

</div>

---

Most high-value RuboCop custom cops live inside private company repositories or are scattered across engineering blog posts. This repository gives you a place to **share anonymized recipes** (no public source repo required) and **copy individual cops directly into your project** to tailor them to your team's conventions.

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

## Use with Coding Agents (Agent Skills)

Install the bundled [Agent Skills](skills/) into your Ruby / Rails project so your coding agent can audit your codebase, recommend matching recipes, or write new custom cops for you:

```bash
npx skills add ken3ypa/awesome-custom-cops
```

Included skills:
- [`adopt-custom-cop`](skills/adopt-custom-cop/SKILL.md) — Inspects your Gemfile, `.rubocop.yml`, and codebase to recommend high-signal recipes with concrete findings, then adapts and installs the ones you pick.
- [`author-custom-cop`](skills/author-custom-cop/SKILL.md) — Turns a team review comment or incident postmortem into a brand-new `RuboCop::Cop::Base` cop with `ExpectOffense` specs.

Example prompt once installed:
> "Scan this repository and suggest custom cops from awesome-custom-cops that would help here."

---

## Recipe Catalog (16 Recipes)

Jump to: [Database & Migrations](#database--migrations) · [Background Jobs](#background-jobs) · [Rails](#rails-views-controllers--time) · [Security & Safety](#security--safety) · [Architecture](#architecture) · [Testing](#testing)

### [Database & Migrations](recipes/database/)
| Recipe | What it prevents | Files |
|---|---|---|
| [Avoid `destroy_all`](recipes/database/avoid_destroy_all/) | Per-row `DELETE` queries and memory spikes from `destroy_all` | [`cop.rb`](recipes/database/avoid_destroy_all/cop.rb) · [`spec`](recipes/database/avoid_destroy_all/cop_spec.rb) |
| [Avoid `dependent: :destroy`](recipes/database/avoid_dependent_destroy/) | Recursive Ruby-level cascading deletes on associations | [`cop.rb`](recipes/database/avoid_dependent_destroy/cop.rb) · [`spec`](recipes/database/avoid_dependent_destroy/cop_spec.rb) |
| [No `add_reference` in Migrations](recipes/database/no_add_reference_in_migrations/) | Implicit non-concurrent index locks from `add_reference` / `t.references` | [`cop.rb`](recipes/database/no_add_reference_in_migrations/cop.rb) · [`spec`](recipes/database/no_add_reference_in_migrations/cop_spec.rb) |
| [Avoid `connection.execute` for Reads](recipes/database/avoid_connection_execute_for_reads/) | Read-only `SELECT` queries hitting the primary DB instead of replicas | [`cop.rb`](recipes/database/avoid_connection_execute_for_reads/cop.rb) · [`spec`](recipes/database/avoid_connection_execute_for_reads/cop_spec.rb) |
| [Require Column `comment:` in Migrations](recipes/database/require_column_comment_in_migrations/) | Undocumented database columns missing a `comment:` option | [`cop.rb`](recipes/database/require_column_comment_in_migrations/cop.rb) · [`spec`](recipes/database/require_column_comment_in_migrations/cop_spec.rb) |

### [Background Jobs](recipes/background_jobs/)
| Recipe | What it prevents | Files |
|---|---|---|
| [No Keyword Args in Sidekiq Worker](recipes/background_jobs/no_keyword_args_in_sidekiq_worker/) | Runtime `ArgumentError` after Sidekiq JSON argument serialization | [`cop.rb`](recipes/background_jobs/no_keyword_args_in_sidekiq_worker/cop.rb) · [`spec`](recipes/background_jobs/no_keyword_args_in_sidekiq_worker/cop_spec.rb) |
| [Require `idempotent!` on Workers](recipes/background_jobs/require_idempotent_worker/) | Shipping background workers without explicit retry/idempotency review | [`cop.rb`](recipes/background_jobs/require_idempotent_worker/cop.rb) · [`spec`](recipes/background_jobs/require_idempotent_worker/cop_spec.rb) |

### [Rails Views, Controllers & Time](recipes/rails/)
| Recipe | What it prevents | Files |
|---|---|---|
| [No `Time.new` Without Args](recipes/rails/no_time_new_without_args/) *(AutoCorrect)* | Bare `Time.new` using OS local time instead of `Time.current` | [`cop.rb`](recipes/rails/no_time_new_without_args/cop.rb) · [`spec`](recipes/rails/no_time_new_without_args/cop_spec.rb) |
| [Require Literal `render` Path](recipes/rails/require_literal_render_path/) | Dynamic template/partial names that break grepability and static checks | [`cop.rb`](recipes/rails/require_literal_render_path/cop.rb) · [`spec`](recipes/rails/require_literal_render_path/cop_spec.rb) |

### [Security & Safety](recipes/security/)
| Recipe | What it prevents | Files |
|---|---|---|
| [No TLS Verification Bypass](recipes/security/no_tls_verification_bypass/) | Shipping `OpenSSL::SSL::VERIFY_NONE` or `verify: false` to production | [`cop.rb`](recipes/security/no_tls_verification_bypass/cop.rb) · [`spec`](recipes/security/no_tls_verification_bypass/cop_spec.rb) |
| [Flag Insecure Hash Algorithms](recipes/security/insecure_hash_algorithm/) | Accidental use of cryptographically weak MD5 / SHA-1 hashes | [`cop.rb`](recipes/security/insecure_hash_algorithm/cop.rb) · [`spec`](recipes/security/insecure_hash_algorithm/cop_spec.rb) |
| [Avoid Dynamic `send`](recipes/security/avoid_dynamic_send/) | Runtime-computed `send` / `public_send` method names | [`cop.rb`](recipes/security/avoid_dynamic_send/cop.rb) · [`spec`](recipes/security/avoid_dynamic_send/cop_spec.rb) |
| [No `Dir.chdir`](recipes/security/no_dir_chdir/) | Thread-unsafe process-global `Dir.chdir` calls under Puma / Sidekiq | [`cop.rb`](recipes/security/no_dir_chdir/cop.rb) · [`spec`](recipes/security/no_dir_chdir/cop_spec.rb) |

### [Architecture](recipes/architecture/)
| Recipe | What it prevents | Files |
|---|---|---|
| [Single Public Method Service](recipes/architecture/single_public_method_service/) | Service objects turning into grab-bag utility classes | [`cop.rb`](recipes/architecture/single_public_method_service/cop.rb) · [`spec`](recipes/architecture/single_public_method_service/cop_spec.rb) |

### [Testing](recipes/testing/)
| Recipe | What it prevents | Files |
|---|---|---|
| [No FactoryBot in Migration Specs](recipes/testing/no_factory_bot_in_migration_specs/) | Historical migration specs breaking as ActiveRecord models evolve | [`cop.rb`](recipes/testing/no_factory_bot_in_migration_specs/cop.rb) · [`spec`](recipes/testing/no_factory_bot_in_migration_specs/cop_spec.rb) |
| [No `sleep` in Specs](recipes/testing/no_sleep_in_specs/) | Slow, timing-flaky specs caused by hardcoded `sleep` calls | [`cop.rb`](recipes/testing/no_sleep_in_specs/cop.rb) · [`spec`](recipes/testing/no_sleep_in_specs/cop_spec.rb) |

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

## Running Specs & Linting Locally

```bash
bundle install
bundle exec rspec
bundle exec rubocop
```

## Contributing

Have a custom cop that saved your team in a **private repository**, or spotted a great pattern in a **tech blog**? Copy [`template/recipe/`](template/recipe/) and submit an anonymized recipe—or open a [Recipe Proposal issue](.github/ISSUE_TEMPLATE/recipe_idea.yml) with just the idea. See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

Released under the [MIT License](LICENSE).
