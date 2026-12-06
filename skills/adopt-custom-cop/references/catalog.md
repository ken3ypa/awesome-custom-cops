# Awesome Custom Cops: recipe catalog reference

Use this catalog to match recipes to a target Ruby or Rails repository during an audit.
When `packages/` exists (Packwerk / modular monolith), include `packages/` alongside `app/` and `lib/` in your grep checks.
Each recipe lives in `awesome-custom-cops` at `recipes/<category>/<recipe_name>/` (`README.md`, `cop.rb`, `cop_spec.rb`).

## Database and migrations (`recipes/database/`)

| Recipe | Stack prerequisite | Quick audit signal (grep / check) | What it catches |
|---|---|---|---|
| `avoid_destroy_all` | ActiveRecord (`app/models/`) | `\.destroy_all\b` in `app/`, `lib/`, `packages/` | Loading all records into memory and running per-row `DELETE` queries |
| `avoid_dependent_destroy` | ActiveRecord (`app/models/`) | `dependent:\s*:destroy` in `app/models/`, `packages/` | Ruby-level cascading deletes (use DB FKs or async cleanup instead) |
| `no_add_reference_in_migrations` | Rails + PostgreSQL without `strong_migrations` | `add_reference\|add_belongs_to\|\.references\b` in `db/migrate/` | Implicit non-concurrent index locks on large tables |
| `avoid_connection_execute_for_reads` | ActiveRecord + primary/replica DB | `connection\.execute` with `SELECT`/`WITH` in `app/`, `lib/`, `packages/` | Read-only queries routed to the primary DB node |
| `require_column_comment_in_migrations` | ActiveRecord (`db/migrate/`) | Existing migrations using `comment:` or schema docs | Undocumented DB columns missing `comment:` options |

## Background jobs (`recipes/background_jobs/`)

| Recipe | Stack prerequisite | Quick audit signal (grep / check) | What it catches |
|---|---|---|---|
| `no_keyword_args_in_sidekiq_worker` | Sidekiq (`sidekiq` in Gemfile) | `def perform.*:` in `app/workers/`, `app/jobs/`, `packages/` | Runtime `ArgumentError` after Sidekiq JSON argument serialization |
| `require_idempotent_worker` | Sidekiq (`sidekiq` in Gemfile) | Workers lacking explicit idempotency/retry declarations | Unreviewed retry or duplication hazards in background jobs |

## Rails views, controllers, and time (`recipes/rails/`)

| Recipe | Stack prerequisite | Quick audit signal (grep / check) | What it catches |
|---|---|---|---|
| `no_time_new_without_args` *(AutoCorrect)* | Rails without `Rails/TimeZone` | `\bTime\.new\b` without args in `app/`, `lib/`, `packages/` | Using OS local timezone instead of `Time.current` |
| `require_literal_render_path` | Rails (`app/controllers/`) | `render\b.*#\{` or `render (partial\|template):` with variable | Dynamic `render` template paths that break grepability and dead-view detection |

## Security and safety (`recipes/security/`)

| Recipe | Stack prerequisite | Quick audit signal (grep / check) | What it catches |
|---|---|---|---|
| `forbid_broad_rescue` | Any Ruby or Rails app | `^\s*rescue(\s+StandardError)?(\s*=>.*)?$` in `app/`, `lib/`, `packages/` | Broad `rescue` / `rescue StandardError` swallowing bugs without re-raising |
| `no_tls_verification_bypass` | Any Ruby app making HTTP calls | `VERIFY_NONE\|verify_peer:\s*false\|verify_hostname:\s*false` | Disabled TLS verification left in production code |
| `insecure_hash_algorithm` | Any Ruby app | `Digest::(MD5\|SHA1)\|OpenSSL::Digest.*(MD5\|SHA1)` | Accidental use of weak MD5 or SHA-1 hashes |
| `avoid_dynamic_send` | Any Ruby app | `\.(public_)?send\([^:'"]` in `app/`, `lib/`, `packages/` | Runtime-computed `send` method names |
| `no_dir_chdir` | Multi-threaded Ruby (Puma / Sidekiq) | `Dir\.chdir` in `app/`, `lib/`, `packages/` | Process-global working directory race conditions |

## Architecture (`recipes/architecture/`)

| Recipe | Stack prerequisite | Quick audit signal (grep / check) | What it catches |
|---|---|---|---|
| `single_public_method_service` | Service object layer (`app/services/`) | Service classes defining multiple public methods beyond `call` | Extra public methods accumulating on service classes |
| `forbid_legacy_superclass` | App migrating off a legacy base class | Legacy base controller / service classes with active subclasses | New classes inheriting from a deprecated superclass |
| `forbid_deprecated_constants` | App phasing out legacy classes/modules | Constants marked deprecated in comments or migration docs | New references to constants slated for removal |

## Testing (`recipes/testing/`)

| Recipe | Stack prerequisite | Quick audit signal (grep / check) | What it catches |
|---|---|---|---|
| `no_factory_bot_in_migration_specs` | RSpec + FactoryBot + `spec/migrations/` | `(FactoryBot\.)?(create\|build)` in `spec/migrations/` | Old migration specs breaking whenever ActiveRecord models change |
| `no_sleep_in_specs` | RSpec or Minitest (`spec/`, `test/`) | `\b(Kernel\.)?sleep\b` in `spec/`, `test/` | Slow, timing-flaky tests caused by hardcoded `sleep` calls |
