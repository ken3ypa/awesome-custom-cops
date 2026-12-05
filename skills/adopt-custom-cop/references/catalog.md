# Awesome Custom Cops — Recipe Catalog Reference

Use this catalog to match recipes to a target Ruby / Rails repository during an audit.
Each recipe lives in `awesome-custom-cops` at `recipes/<category>/<recipe_name>/` (`README.md`, `cop.rb`, `cop_spec.rb`).

---

## Database & Migrations (`recipes/database/`)

| Recipe | Stack Prerequisite | Quick Audit Signal (grep / check) | What It Prevents |
|---|---|---|---|
| `avoid_destroy_all` | ActiveRecord (`app/models/`) | `\.destroy_all\b` in `app/`, `lib/` | Loading all records into memory and running per-row `DELETE` queries |
| `avoid_dependent_destroy` | ActiveRecord (`app/models/`) | `dependent:\s*:destroy` in `app/models/` | Recursive Ruby-level cascading deletes; nudges toward DB FKs or async cleanup |
| `no_add_reference_in_migrations` | Rails + PostgreSQL (`db/migrate/`) | `add_reference\|add_belongs_to\|\.references\b` in `db/migrate/` | Implicit non-concurrent index locks on large tables |
| `avoid_connection_execute_for_reads` | ActiveRecord + Primary/Replica DB | `connection\.execute` with `SELECT`/`WITH` in `app/`, `lib/` | Read-only queries accidentally routed to the primary DB node |
| `require_column_comment_in_migrations` | ActiveRecord (`db/migrate/`) | Existing migrations already using `comment:` or schema docs | Undocumented DB columns missing `comment:` options |

---

## Background Jobs (`recipes/background_jobs/`)

| Recipe | Stack Prerequisite | Quick Audit Signal (grep / check) | What It Prevents |
|---|---|---|---|
| `no_keyword_args_in_sidekiq_worker` | Sidekiq (`sidekiq` in Gemfile) | `def perform.*:` in `app/workers/`, `app/jobs/` | Runtime `ArgumentError` after Sidekiq JSON argument serialization |
| `require_idempotent_worker` | Sidekiq (`sidekiq` in Gemfile) | Workers lacking explicit idempotency/retry declarations | Unreviewed retry/duplication hazards in background jobs |

---

## Rails Views, Controllers & Time (`recipes/rails/`)

| Recipe | Stack Prerequisite | Quick Audit Signal (grep / check) | What It Prevents |
|---|---|---|---|
| `no_time_new_without_args` *(AutoCorrect)* | Rails (`Time.current` / `Time.zone`) | `\bTime\.new\b` without args in `app/`, `lib/` | Using OS local timezone instead of `Time.current` |
| `require_literal_render_path` | Rails (`app/controllers/`) | `render\b.*#\{` or `render (partial\|template):` with variable | Dynamic `render` template paths that break grepability and dead-view detection |

---

## Security & Safety (`recipes/security/`)

| Recipe | Stack Prerequisite | Quick Audit Signal (grep / check) | What It Prevents |
|---|---|---|---|
| `no_tls_verification_bypass` | Any Ruby app making HTTP calls | `VERIFY_NONE\|verify_peer:\s*false\|verify:\s*false` | Shipping disabled TLS verification from local debugging to production |
| `insecure_hash_algorithm` | Any Ruby app | `Digest::(MD5\|SHA1)\|OpenSSL::Digest.*(MD5\|SHA1)` | Accidental use of weak MD5 / SHA-1 hashes |
| `avoid_dynamic_send` | Any Ruby app | `\.(public_)?send\([^:'"]` in `app/`, `lib/` | Runtime-computed `send` method names hurting security and grepability |
| `no_dir_chdir` | Multi-threaded Ruby (Puma / Sidekiq) | `Dir\.chdir` in `app/`, `lib/` | Process-global working directory race conditions |

---

## Architecture (`recipes/architecture/`)

| Recipe | Stack Prerequisite | Quick Audit Signal (grep / check) | What It Prevents |
|---|---|---|---|
| `single_public_method_service` | Service object layer (`app/services/`) | Service classes defining multiple public methods beyond `call` | Service objects degrading into unfocused utility bags |

---

## Testing (`recipes/testing/`)

| Recipe | Stack Prerequisite | Quick Audit Signal (grep / check) | What It Prevents |
|---|---|---|---|
| `no_factory_bot_in_migration_specs` | RSpec + FactoryBot + `spec/migrations/` | `(FactoryBot\.)?(create\|build)` in `spec/migrations/` | Old migration specs breaking whenever ActiveRecord models change |
| `no_sleep_in_specs` | RSpec or Minitest (`spec/`, `test/`) | `\b(Kernel\.)?sleep\b` in `spec/`, `test/` | Slow, timing-flaky tests caused by hardcoded `sleep` calls |
