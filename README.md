<div align="center">

# Awesome Custom Cops

Standalone RuboCop custom cops (`cop.rb` + `cop_spec.rb`) you can copy into a Ruby or Rails app.

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Ruby 3.4+](https://img.shields.io/badge/ruby-3.4%2B-cc342d.svg)](Gemfile)
[![RuboCop 1.72+](https://img.shields.io/badge/rubocop-1.72%2B-black.svg)](Gemfile)
[![Agent Skills](https://img.shields.io/badge/agent%20skills-2%20included-2ea44f.svg)](skills/)

<p>
  <a href="#how-to-use-a-recipe">Quick Start</a> ·
  <a href="#agent-skills">Agent Skills</a> ·
  <a href="#recipes-19">Recipes</a> ·
  <a href="#oss-cop-repositories">OSS Repos</a> ·
  <a href="#guides-and-tools">Guides</a> ·
  <a href="CONTRIBUTING.md">Contributing</a>
</p>

</div>

Most custom RuboCop cops live in private company repos or sit buried in blog posts. Copy a single cop from here into your own app and edit it for your conventions without adding another gem dependency. Every recipe runs against RuboCop in CI.

## How to use a recipe

Each directory under [`recipes/`](recipes/) has three files:

```text
recipes/<category>/<recipe_name>/
├── README.md     # Motivation, examples, and .rubocop.yml snippet
├── cop.rb        # RuboCop::Cop::Base subclass to copy and edit
└── cop_spec.rb   # RSpec tests
```

1. Pick a recipe from the tables below.
2. Copy `cop.rb` into your app (for example `lib/rubocop/cop/custom/<name>.rb`).
3. Require it in `.rubocop.yml` and adjust `Include`, `Exclude`, or `MSG` for your codebase.

## Agent skills

Install the two [Agent Skills](skills/) in this repo so a coding agent can check which recipes fit your project or write a new cop for you:

```bash
npx skills add ken3ypa/awesome-custom-cops
```

- [`adopt-custom-cop`](skills/adopt-custom-cop/SKILL.md): reads your `Gemfile`, `.rubocop.yml`, and codebase, suggests matching recipes with actual file matches, and installs the ones you pick.
- [`author-custom-cop`](skills/author-custom-cop/SKILL.md): writes a new `RuboCop::Cop::Base` cop and RSpec suite from a review comment or bug report.

Example prompt:

> "Check this repo and suggest custom cops from awesome-custom-cops that would help here."

## Recipes (19)

Jump to: [Database and migrations](#database-and-migrations) · [Background jobs](#background-jobs) · [Rails](#rails-views-controllers-and-time) · [Security and safety](#security-and-safety) · [Architecture](#architecture) · [Testing](#testing)

### [Database and migrations](recipes/database/)
| Recipe | What it catches | Files |
|---|---|---|
| [Avoid `destroy_all`](recipes/database/avoid_destroy_all/) | Per-row `DELETE` queries and memory bloat from `destroy_all` | [`cop.rb`](recipes/database/avoid_destroy_all/cop.rb) · [`spec`](recipes/database/avoid_destroy_all/cop_spec.rb) |
| [Avoid `dependent: :destroy`](recipes/database/avoid_dependent_destroy/) | Ruby-level cascading deletes on ActiveRecord associations | [`cop.rb`](recipes/database/avoid_dependent_destroy/cop.rb) · [`spec`](recipes/database/avoid_dependent_destroy/cop_spec.rb) |
| [No `add_reference` in migrations](recipes/database/no_add_reference_in_migrations/) | Non-concurrent index locks created implicitly by `add_reference` / `t.references` | [`cop.rb`](recipes/database/no_add_reference_in_migrations/cop.rb) · [`spec`](recipes/database/no_add_reference_in_migrations/cop_spec.rb) |
| [Avoid `connection.execute` for reads](recipes/database/avoid_connection_execute_for_reads/) | `SELECT` queries hitting the primary DB instead of a replica | [`cop.rb`](recipes/database/avoid_connection_execute_for_reads/cop.rb) · [`spec`](recipes/database/avoid_connection_execute_for_reads/cop_spec.rb) |
| [Require column `comment:` in migrations](recipes/database/require_column_comment_in_migrations/) | New columns added without a `comment:` option | [`cop.rb`](recipes/database/require_column_comment_in_migrations/cop.rb) · [`spec`](recipes/database/require_column_comment_in_migrations/cop_spec.rb) |

### [Background jobs](recipes/background_jobs/)
| Recipe | What it catches | Files |
|---|---|---|
| [No keyword args in Sidekiq worker](recipes/background_jobs/no_keyword_args_in_sidekiq_worker/) | Keyword arguments in `perform` that fail after JSON serialization | [`cop.rb`](recipes/background_jobs/no_keyword_args_in_sidekiq_worker/cop.rb) · [`spec`](recipes/background_jobs/no_keyword_args_in_sidekiq_worker/cop_spec.rb) |
| [Require `idempotent!` on workers](recipes/background_jobs/require_idempotent_worker/) | Sidekiq workers missing an explicit `idempotent!` declaration | [`cop.rb`](recipes/background_jobs/require_idempotent_worker/cop.rb) · [`spec`](recipes/background_jobs/require_idempotent_worker/cop_spec.rb) |

### [Rails views, controllers, and time](recipes/rails/)
| Recipe | What it catches | Files |
|---|---|---|
| [No `Time.new` without args](recipes/rails/no_time_new_without_args/) *(AutoCorrect)* | Bare `Time.new` using OS local time instead of `Time.current` | [`cop.rb`](recipes/rails/no_time_new_without_args/cop.rb) · [`spec`](recipes/rails/no_time_new_without_args/cop_spec.rb) |
| [Require literal `render` path](recipes/rails/require_literal_render_path/) | Dynamic `render` paths that break `git grep` and dead-template checks | [`cop.rb`](recipes/rails/require_literal_render_path/cop.rb) · [`spec`](recipes/rails/require_literal_render_path/cop_spec.rb) |

### [Security and safety](recipes/security/)
| Recipe | What it catches | Files |
|---|---|---|
| [Forbid broad `rescue StandardError`](recipes/security/forbid_broad_rescue/) | Broad `rescue` / `rescue StandardError` swallowing bugs without re-raising | [`cop.rb`](recipes/security/forbid_broad_rescue/cop.rb) · [`spec`](recipes/security/forbid_broad_rescue/cop_spec.rb) |
| [No TLS verification bypass](recipes/security/no_tls_verification_bypass/) | `OpenSSL::SSL::VERIFY_NONE` or `verify: false` left in code | [`cop.rb`](recipes/security/no_tls_verification_bypass/cop.rb) · [`spec`](recipes/security/no_tls_verification_bypass/cop_spec.rb) |
| [Flag insecure hash algorithms](recipes/security/insecure_hash_algorithm/) | Accidental MD5 or SHA-1 usage via `Digest` / `OpenSSL::Digest` | [`cop.rb`](recipes/security/insecure_hash_algorithm/cop.rb) · [`spec`](recipes/security/insecure_hash_algorithm/cop_spec.rb) |
| [Avoid dynamic `send`](recipes/security/avoid_dynamic_send/) | `send` / `public_send` called with a runtime variable or interpolation | [`cop.rb`](recipes/security/avoid_dynamic_send/cop.rb) · [`spec`](recipes/security/avoid_dynamic_send/cop_spec.rb) |
| [No `Dir.chdir`](recipes/security/no_dir_chdir/) | Process-global `Dir.chdir` calls that race under Puma or Sidekiq | [`cop.rb`](recipes/security/no_dir_chdir/cop.rb) · [`spec`](recipes/security/no_dir_chdir/cop_spec.rb) |

### [Architecture](recipes/architecture/)
| Recipe | What it catches | Files |
|---|---|---|
| [Single public method service](recipes/architecture/single_public_method_service/) | Extra public methods added to `app/services/` classes beyond `call` | [`cop.rb`](recipes/architecture/single_public_method_service/cop.rb) · [`spec`](recipes/architecture/single_public_method_service/cop_spec.rb) |
| [Forbid legacy superclass](recipes/architecture/forbid_legacy_superclass/) | New classes inheriting from a deprecated base class during migration | [`cop.rb`](recipes/architecture/forbid_legacy_superclass/cop.rb) · [`spec`](recipes/architecture/forbid_legacy_superclass/cop_spec.rb) |
| [Forbid deprecated constants](recipes/architecture/forbid_deprecated_constants/) | New references to deprecated constants slated for removal | [`cop.rb`](recipes/architecture/forbid_deprecated_constants/cop.rb) · [`spec`](recipes/architecture/forbid_deprecated_constants/cop_spec.rb) |

### [Testing](recipes/testing/)
| Recipe | What it catches | Files |
|---|---|---|
| [No FactoryBot in migration specs](recipes/testing/no_factory_bot_in_migration_specs/) | Migration specs calling `create`/`build` instead of isolated table helpers | [`cop.rb`](recipes/testing/no_factory_bot_in_migration_specs/cop.rb) · [`spec`](recipes/testing/no_factory_bot_in_migration_specs/cop_spec.rb) |
| [No `sleep` in specs](recipes/testing/no_sleep_in_specs/) | Hardcoded `sleep` / `Kernel.sleep` calls in tests | [`cop.rb`](recipes/testing/no_sleep_in_specs/cop.rb) · [`spec`](recipes/testing/no_sleep_in_specs/cop_spec.rb) |

## OSS cop repositories

Public repos with large custom cop directories worth reading:

- [gitlab-org/gitlab (`rubocop/cop/`)](https://gitlab.com/gitlab-org/gitlab/-/tree/master/rubocop/cop) and [gitlab-styles](https://gitlab.com/gitlab-org/ruby/gems/gitlab-styles): PostgreSQL migration safety, Sidekiq, and RSpec cops.
- [github/rubocop-github](https://github.com/github/rubocop-github): view/controller render checks and security cops.
- [discourse/rubocop-discourse](https://github.com/discourse/rubocop-discourse): migration, thread-safety, TLS, and plugin cops.
- [instructure/canvas-lms (`gems/rubocop-canvas`)](https://github.com/instructure/canvas-lms/tree/master/gems/rubocop-canvas): internal cops inside a large Rails app.
- [rubyatscale/rubocop-packs](https://github.com/rubyatscale/rubocop-packs): Packwerk boundary rules.
- [Shopify/rubocop-sorbet](https://github.com/Shopify/rubocop-sorbet): Sorbet typing rules.
- [andyw8/rubocop-view_component](https://github.com/andyw8/rubocop-view_component): ViewComponent checks.
- [jeromedalbert/rubocop-obsession](https://github.com/jeromedalbert/rubocop-obsession): method ordering and readability rules.

## Guides and tools

- [RuboCop Development Guide](https://docs.rubocop.org/rubocop/development.html): writing custom cops, specs, and autocorrectors.
- [RuboCop Plugins](https://docs.rubocop.org/rubocop/plugins.html) and [Plugin Migration Guide](https://docs.rubocop.org/rubocop/plugin_migration_guide.html): packaging custom cops with `lint_roller`.
- [RuboCop AST NodePattern Docs](https://docs.rubocop.org/rubocop-ast/node_pattern.html): syntax for `def_node_matcher`.
- [rubocop-extension-generator](https://github.com/rubocop/rubocop-extension-generator): official generator for standalone cop gems.
- [Thoughtbot: RuboCop: Custom Cops for Custom Needs](https://thoughtbot.com/blog/rubocop-custom-cops-for-custom-needs): checking app-specific invariants like feature flags.
- [ANDPAD Tech Blog: Custom Cop Creation Guide (AutoCorrect: contextual)](https://tech.andpad.co.jp/entry/2024/12/03/100000) `[JP]`: AST matching and contextual autocorrect.
- [Money Forward Engineers' Blog: Creating Custom Rules in RuboCop](https://moneyforward-dev.jp/entry/2021/09/02/rubocop/) `[JP]`: adding project-specific cops to a Rails app.

## Development

```bash
bundle install
bundle exec rspec
bundle exec rubocop
```

## Contributing

Have a custom cop from a private repo or a pattern from a blog post? Copy [`template/recipe/`](template/recipe/) to submit an anonymized recipe, or open a [recipe proposal issue](.github/ISSUE_TEMPLATE/recipe_idea.yml) with an idea. See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT License](LICENSE).
