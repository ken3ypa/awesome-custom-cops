# Awesome Custom Cops

A curated catalog of practical **RuboCop custom cop ideas and patterns** from real-world Ruby and Rails codebases.

Rather than listing whole RuboCop extension gems, this repository focuses on **what problems a custom cop can prevent**—each entry describes the intent and a minimal `bad / good` example so the idea stays useful even as RuboCop versions evolve, paired with commit-pinned references to production implementations.

## Contents

- [Database & Migrations](#database--migrations)
- [Performance & Background Jobs](#performance--background-jobs)
- [Rails Views & Controllers](#rails-views--controllers)
- [Security & Safety](#security--safety)
- [Architecture & Code Structure](#architecture--code-structure)
- [Testing](#testing)
- [Real-World Cop Repositories](#real-world-cop-repositories)
- [Guides & Tooling](#guides--tooling)

---

## Database & Migrations

### Avoid `dependent: :destroy` on associations
- **Why**: Application-level cascading deletes load records into memory and run callbacks one by one, causing slow requests or lock contention at scale. Prefer database-level foreign keys (`ON DELETE CASCADE`) or explicit cleanup jobs.
- **Pattern**:
  ```ruby
  # bad
  has_many :comments, dependent: :destroy

  # good
  has_many :comments # backed by a foreign key constraint or async cleanup
  ```
- **Reference**: GitLab [`Cop/ActiveRecordDependent`](https://gitlab.com/gitlab-org/gitlab/-/blob/ded4536ee0439c9d9c0f1640be83f7b7b671a756/rubocop/cop/active_record_dependent.rb)

### Guard risky updates on large tables in migrations
- **Why**: Running unfiltered updates or lock-heavy DDL against high-traffic tables during deploys can cause downtime. Keep a list of large tables and block unsafe migration operations in CI.
- **Pattern**:
  ```ruby
  # bad (in a migration targeting a huge table)
  update_column_in_batches(:events, :archived, false)

  # good
  # Use a background migration / batched backfill strategy
  ```
- **Reference**: GitLab [`Migration/UpdateLargeTable`](https://gitlab.com/gitlab-org/gitlab/-/blob/ded4536ee0439c9d9c0f1640be83f7b7b671a756/rubocop/cop/migration/update_large_table.rb)

### Avoid `add_reference` / `t.references` magic in migrations
- **Why**: `add_reference` implicitly creates a non-concurrent index by default, which locks large PostgreSQL tables. Requiring explicit column + concurrent index steps makes lock behavior visible in review.
- **Pattern**:
  ```ruby
  # bad
  add_reference :posts, :author

  # good
  add_column :posts, :author_id, :bigint
  add_index :posts, :author_id, algorithm: :concurrently
  ```
- **Reference**: Discourse [`Discourse/NoAddReferenceActiveRecordMigrations`](https://github.com/discourse/rubocop-discourse/blob/cf2d4fbb473b0f23bb805c851a1868d53957488d/lib/rubocop/cop/discourse/no_add_reference_active_record_migrations.rb)

### Avoid `connection.execute` for read queries
- **Why**: In primary/replica setups, `connection.execute` typically routes to the primary database node. Requiring `select_all` (or ActiveRecord query methods) keeps read traffic on replicas.
- **Pattern**:
  ```ruby
  # bad
  connection.execute("SELECT * FROM reports")

  # good
  connection.select_all("SELECT * FROM reports")
  ```
- **Reference**: GitLab [`Database/AvoidUsingConnectionExecute`](https://gitlab.com/gitlab-org/gitlab/-/blob/ded4536ee0439c9d9c0f1640be83f7b7b671a756/rubocop/cop/database/avoid_using_connection_execute.rb)

### Require a test factory for every new table
- **Why**: Catch missing FactoryBot definitions as soon as a new table is introduced in a migration, keeping schema and test helpers in sync.
- **Reference**: GitLab [`Migration/EnsureFactoryForTable`](https://gitlab.com/gitlab-org/gitlab/-/blob/ded4536ee0439c9d9c0f1640be83f7b7b671a756/rubocop/cop/migration/ensure_factory_for_table.rb)

---

## Performance & Background Jobs

### Avoid `destroy_all`
- **Why**: `destroy_all` instantiates every matching ActiveRecord object and issues individual `DELETE` queries. Flagging it nudges teams toward `delete_all` or batched deletion when callbacks are unnecessary.
- **Pattern**:
  ```ruby
  # bad
  Session.where("expires_at < ?", Time.current).destroy_all

  # good
  Session.where("expires_at < ?", Time.current).delete_all
  ```
- **Reference**: GitLab [`Cop/DestroyAll`](https://gitlab.com/gitlab-org/gitlab/-/blob/ded4536ee0439c9d9c0f1640be83f7b7b671a756/rubocop/cop/destroy_all.rb)

### Forbid keyword arguments in Sidekiq workers
- **Why**: Sidekiq serializes job arguments as JSON arrays, which turns symbol keys into strings and breaks Ruby keyword arguments at runtime.
- **Pattern**:
  ```ruby
  # bad
  class SyncWorker
    def perform(user_id:, force: false); end
  end

  # good
  class SyncWorker
    def perform(user_id, options = {}); end
  end
  ```
- **Reference**: GitLab [`Cop/AvoidKeywordArgumentsInSidekiqWorkers`](https://gitlab.com/gitlab-org/gitlab/-/blob/ded4536ee0439c9d9c0f1640be83f7b7b671a756/rubocop/cop/avoid_keyword_arguments_in_sidekiq_workers.rb)

### Enforce explicit idempotency declarations on background workers
- **Why**: Requiring each worker class to explicitly declare idempotency (or document why it is not idempotent) makes retries and deduplication safe by default.
- **Pattern**:
  ```ruby
  # bad
  class InvoiceSyncWorker
    def perform(invoice_id); end
  end

  # good
  class InvoiceSyncWorker
    idempotent!
    def perform(invoice_id); end
  end
  ```
- **Reference**: GitLab [`Scalability/IdempotentWorker`](https://gitlab.com/gitlab-org/gitlab/-/blob/ded4536ee0439c9d9c0f1640be83f7b7b671a756/rubocop/cop/scalability/idempotent_worker.rb)

---

## Rails Views & Controllers

### Verify that rendered templates and partials exist on disk
- **Why**: Catch typos and dangling references to deleted templates statically in CI instead of waiting for `ActionView::MissingTemplate` in production.
- **Pattern**:
  ```ruby
  # bad (if app/views/articles/_card.html.erb does not exist)
  render "articles/card"
  ```
- **References**:
  - GitHub [`GitHub/RailsControllerRenderPathsExist`](https://github.com/github/rubocop-github/blob/c73612fa0d6b9ff0e07c209d8a957abe995ed285/lib/rubocop/cop/github/rails_controller_render_paths_exist.rb)
  - GitHub [`GitHub/RailsViewRenderPathsExist`](https://github.com/github/rubocop-github/blob/c73612fa0d6b9ff0e07c209d8a957abe995ed285/lib/rubocop/cop/github/rails_view_render_paths_exist.rb)

### Require literal template paths and local keys in `render`
- **Why**: Dynamic template names or `locals` hashes break static analysis and grepability. Enforcing literals makes dead-template detection and refactoring safe.
- **Pattern**:
  ```ruby
  # bad
  render "widgets/#{kind}", locals: dynamic_locals

  # good
  render "widgets/chart", locals: { data: @data }
  ```
- **References**:
  - GitHub [`GitHub/RailsControllerRenderLiteral`](https://github.com/github/rubocop-github/blob/c73612fa0d6b9ff0e07c209d8a957abe995ed285/lib/rubocop/cop/github/rails_controller_render_literal.rb)
  - GitHub [`GitHub/RailsViewRenderLiteral`](https://github.com/github/rubocop-github/blob/c73612fa0d6b9ff0e07c209d8a957abe995ed285/lib/rubocop/cop/github/rails_view_render_literal.rb)

### Enforce shorthand `render` syntax in controllers
- **Why**: Keeps controller rendering uniform and easier to scan across a large app.
- **Pattern**:
  ```ruby
  # bad
  render template: "orders/show"

  # good
  render "orders/show"
  ```
- **Reference**: GitHub [`GitHub/RailsControllerRenderShorthand`](https://github.com/github/rubocop-github/blob/c73612fa0d6b9ff0e07c209d8a957abe995ed285/lib/rubocop/cop/github/rails_controller_render_shorthand.rb)

---

## Security & Safety

### Forbid disabling TLS certificate or hostname verification
- **Why**: Prevents `OpenSSL::SSL::VERIFY_NONE` or `verify_peer: false` from slipping into production code from local debugging sessions.
- **Pattern**:
  ```ruby
  # bad
  http.verify_mode = OpenSSL::SSL::VERIFY_NONE

  # good
  http.verify_mode = OpenSSL::SSL::VERIFY_PEER
  ```
- **Reference**: Discourse [`Discourse/NoTlsVerificationBypass`](https://github.com/discourse/rubocop-discourse/blob/cf2d4fbb473b0f23bb805c851a1868d53957488d/lib/rubocop/cop/discourse/no_tls_verification_bypass.rb)

### Flag weak cryptographic hash algorithms (MD5 / SHA-1)
- **Why**: Catches accidental use of MD5 or SHA-1 for tokens, signatures, or integrity checks where SHA-256 or stronger is expected.
- **Pattern**:
  ```ruby
  # bad
  Digest::MD5.hexdigest(payload)

  # good
  Digest::SHA256.hexdigest(payload)
  ```
- **Reference**: GitHub [`GitHub/InsecureHashAlgorithm`](https://github.com/github/rubocop-github/blob/c73612fa0d6b9ff0e07c209d8a957abe995ed285/lib/rubocop/cop/github/insecure_hash_algorithm.rb)

### Discourage `Object#send` with dynamic method names
- **Why**: Calling `.send(var)` with runtime values hurts static discoverability and can become a security vulnerability if user input reaches `var`. Prefer an explicit `case` dispatch.
- **Pattern**:
  ```ruby
  # bad
  exporter.public_send(format_name)

  # good
  case format_name
  when "csv" then exporter.csv
  when "json" then exporter.json
  end
  ```
- **Reference**: GitHub [`GitHub/AvoidObjectSendWithDynamicMethod`](https://github.com/github/rubocop-github/blob/c73612fa0d6b9ff0e07c209d8a957abe995ed285/lib/rubocop/cop/github/avoid_object_send_with_dynamic_method.rb)

### Forbid `Dir.chdir` in multi-threaded apps
- **Why**: `Dir.chdir` mutates process-wide working directory state and is not thread-safe under Puma or Sidekiq.
- **Pattern**:
  ```ruby
  # bad
  Dir.chdir(tmp_path) { run_tool }

  # good
  Open3.capture3("tool", chdir: tmp_path)
  ```
- **Reference**: Discourse [`Discourse/NoChdir`](https://github.com/discourse/rubocop-discourse/blob/cf2d4fbb473b0f23bb805c851a1868d53957488d/lib/rubocop/cop/discourse/no_chdir.rb)

### Block deprecated stdlib APIs (`URI.escape` / `Time.new` without args)
- **Why**: Prevents re-introducing removed or timezone-unsafe APIs during Ruby/Rails upgrades or via copy-pasted snippets.
- **References**:
  - Discourse [`Discourse/NoUriEscapeEncode`](https://github.com/discourse/rubocop-discourse/blob/cf2d4fbb473b0f23bb805c851a1868d53957488d/lib/rubocop/cop/discourse/no_uri_escape_encode.rb)
  - Discourse [`Discourse/NoTimeNewWithoutArgs`](https://github.com/discourse/rubocop-discourse/blob/cf2d4fbb473b0f23bb805c851a1868d53957488d/lib/rubocop/cop/discourse/no_time_new_without_args.rb)

---

## Architecture & Code Structure

### Enforce pack root namespaces & documented public APIs
- **Why**: In modular monoliths (Packwerk / `packs-rails`), custom cops keep package boundaries clean by ensuring every pack owns a single top-level namespace and documents its public surface.
- **References**:
  - Ruby at Scale [`Packs/RootNamespaceIsPackName`](https://github.com/rubyatscale/rubocop-packs/blob/07427c144bdc71039789ba29076acdc409b0db32/lib/rubocop/cop/packs/root_namespace_is_pack_name.rb)
  - Ruby at Scale [`Packs/DocumentedPublicApis`](https://github.com/rubyatscale/rubocop-packs/blob/07427c144bdc71039789ba29076acdc409b0db32/lib/rubocop/cop/packs/documented_public_apis.rb)

### Restrict escape hatches in gradual typing (`T.unsafe`)
- **Why**: When adopting Sorbet, forbidding escape hatches like `T.unsafe` in new code prevents silent type-safety regressions.
- **Reference**: Shopify [`Sorbet/ForbidTUnsafe`](https://github.com/Shopify/rubocop-sorbet/blob/a714118b4ba52bb5c3e850cd2e683f2955f5383c/lib/rubocop/cop/sorbet/forbid_t_unsafe.rb)

### Enforce top-down method ordering (step-down rule)
- **Why**: Keeps callers above callees so classes read like a narrative from high-level entrypoints down to helpers.
- **Reference**: [`Obsession/MethodOrder`](https://github.com/jeromedalbert/rubocop-obsession/blob/70d4fff5ca41f55d35293880c8339173baca1763/lib/rubocop/cop/obsession/method_order.rb)

---

## Testing

### Forbid FactoryBot inside migration specs
- **Why**: Factories depend on current model validations and associations. Using them inside historical migration specs causes old tests to break whenever models change; use isolated table helpers instead.
- **Pattern**:
  ```ruby
  # bad (in spec/migrations/)
  create(:user)

  # good
  table(:users).create!(email: "a@example.com")
  ```
- **Reference**: GitLab [`RSpec/FactoriesInMigrationSpecs`](https://gitlab.com/gitlab-org/gitlab/-/blob/ded4536ee0439c9d9c0f1640be83f7b7b671a756/rubocop/cop/rspec/factories_in_migration_specs.rb)

### Disallow mocking background job enqueuing
- **Why**: Stubbing job enqueue calls hides serialization or interface bugs. Prefer the job runner's test helpers to assert real enqueued jobs.
- **Reference**: Discourse [`Discourse/NoMockingJobs`](https://github.com/discourse/rubocop-discourse/blob/cf2d4fbb473b0f23bb805c851a1868d53957488d/lib/rubocop/cop/discourse/no_mocking_jobs.rb)

### Enforce safe time equality matchers in specs
- **Why**: Direct equality checks on `Time` objects frequently flake due to sub-second precision differences between Ruby and the database.
- **Reference**: Discourse [`Discourse/TimeEqMatcher`](https://github.com/discourse/rubocop-discourse/blob/cf2d4fbb473b0f23bb805c851a1868d53957488d/lib/rubocop/cop/discourse/time_eq_matcher.rb)

---

## Real-World Cop Repositories

Open-source codebases and gems worth browsing for custom cop patterns:

- [gitlab-org/gitlab (`rubocop/cop/`)](https://gitlab.com/gitlab-org/gitlab/-/tree/master/rubocop/cop) & [gitlab-styles](https://gitlab.com/gitlab-org/ruby/gems/gitlab-styles) — Large-scale Rails, PostgreSQL migration safety, Sidekiq, and RSpec rules.
- [github/rubocop-github](https://github.com/github/rubocop-github) — Rails view/controller static checks and security rules.
- [discourse/rubocop-discourse](https://github.com/discourse/rubocop-discourse) — Migration safety, thread safety, TLS verification, and plugin conventions.
- [instructure/canvas-lms (`gems/rubocop-canvas`)](https://github.com/instructure/canvas-lms/tree/master/gems/rubocop-canvas) — Internal custom cops bundled inside a large Rails monolith.
- [rubyatscale/rubocop-packs](https://github.com/rubyatscale/rubocop-packs) — Modular monolith boundary enforcement.
- [Shopify/rubocop-sorbet](https://github.com/Shopify/rubocop-sorbet) — Gradual typing guardrails for Sorbet.
- [andyw8/rubocop-view_component](https://github.com/andyw8/rubocop-view_component) — Best practices for ViewComponent.
- [jeromedalbert/rubocop-obsession](https://github.com/jeromedalbert/rubocop-obsession) — Opinionated readability and structure cops.

---

## Guides & Tooling

- [RuboCop Development Guide](https://docs.rubocop.org/rubocop/development.html) — Official guide to authoring custom cops, specs, and autocorrections.
- [RuboCop Plugins](https://docs.rubocop.org/rubocop/plugins.html) & [Plugin Migration Guide](https://docs.rubocop.org/rubocop/plugin_migration_guide.html) — Packaging custom cops with RuboCop's modern plugin architecture (`lint_roller`).
- [RuboCop AST NodePattern Docs](https://docs.rubocop.org/rubocop-ast/node_pattern.html) — Reference for writing `def_node_matcher` AST patterns.
- [rubocop-extension-generator](https://github.com/rubocop/rubocop-extension-generator) — Official CLI scaffold for standalone custom cop gems.
- [Thoughtbot: RuboCop: Custom Cops for Custom Needs](https://thoughtbot.com/blog/rubocop-custom-cops-for-custom-needs) — Practical walkthrough on checking domain invariants (such as feature flags) with custom cops.
- [ANDPAD Tech Blog: Custom Cop Creation Guide (AutoCorrect: contextual)](https://tech.andpad.co.jp/entry/2024/12/03/100000) `[JP]` — Modern guide covering AST matching and contextual autocorrect.
- [Money Forward Engineers' Blog: Creating Custom Rules in RuboCop](https://moneyforward-dev.jp/entry/2021/09/02/rubocop/) `[JP]` — Intro walkthrough for introducing project-specific cops in production.

---

## Contributing

Contributions are welcome! Please see [CONTRIBUTING.md](CONTRIBUTING.md) for entry format and permalink guidelines.
