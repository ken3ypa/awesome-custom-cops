---
name: adopt-custom-cop
description: >-
  Audit a Ruby or Rails repository against the Awesome Custom Cops recipe catalog,
  recommend fitting custom RuboCop cops backed by concrete findings from the
  codebase, and install adapted cop.rb + RSpec + .rubocop.yml configuration.
  Use when the user asks to find custom cops suited to their current project,
  audit their Rails app for missing RuboCop guardrails, or adopt a recipe from
  awesome-custom-cops.
---

# Adopt Custom Cops

Inspect the current Ruby or Rails repository, pick which recipes from `awesome-custom-cops` fit this codebase, and install the ones the user chooses using local conventions.

## Principles

- Ground every recommendation in actual repository signals (Gemfile dependencies, directory layout, existing `.rubocop.yml`, and real code patterns). Skip Sidekiq cops when the repo has no Sidekiq, and skip rules already enforced.
- Ask before editing files during an audit. Show a short ranked list first and let the user choose which recipes to adopt.
- Match local conventions: keep the repository's existing custom cop directory, Ruby namespace, RuboCop loader (`plugins:` vs `require:`), `inherit_from:` layout, and test framework (RSpec vs Minitest).

## Step 1: Inspect the target repository

Gather these facts before making recommendations:

1. Stack and gems (`Gemfile` / `Gemfile.lock`):
   - Rails / ActiveRecord? PostgreSQL vs MySQL?
   - Background jobs: Sidekiq (`sidekiq`), Solid Queue, GoodJob?
   - Modularity: Packwerk (`packwerk` / `packages/` directory)?
   - Tests: RSpec (`rspec-rails`), FactoryBot (`factory_bot`), Minitest?
   - RuboCop version and enabled extensions (`rubocop-rails`, `rubocop-rspec`, `rubocop-performance`, `strong_migrations`, `brakeman`).
2. Existing RuboCop conventions (`.rubocop.yml`, `inherit_from:` files, `.rubocop_todo.yml`):
   - Inspect `require:` entries in `.rubocop.yml` to locate existing custom cops (commonly `lib/rubocop/cop/`, `lib/cops/`, or `rubocop/cop/`) and their specs (`spec/rubocop/cop/`, `spec/rubocop/custom_cop/`).
   - Note the Ruby namespace (`Custom/`, `MyApp/`, `Cop/`) and whether existing cops freeze legacy offenses in `.rubocop_todo.yml` or per-cop files (e.g. `.rubocop_<rule>.yml` loaded via `inherit_from:` with `inherit_mode: merge: [Exclude]`).
   - Check whether existing cops or gems already cover any catalog pattern.
3. Codebase signals (using `references/catalog.md`):
   - Read `references/catalog.md` in this skill directory for all recipes, stack prerequisites, and grep heuristics.
   - Scan `app/`, `lib/`, and `packages/` (if Packwerk is present), plus `db/migrate/` and `spec/` / `test/`.
   - Count concrete matches (`.destroy_all`, `dependent: :destroy`, `sleep`, `VERIFY_NONE`, `rescue StandardError`, `add_reference`, `Dir.chdir`, `Time.new`).

## Step 2: Present a ranked shortlist

Present 3 to 6 candidates in three groups:

- High priority (matches found now): recipes with actual hits in the codebase, including the file count and 1 or 2 example paths.
- Preventive guardrails (0 current hits, cheap to enable): recipes matching the stack that can be enabled immediately with zero cleanup.
- Skipped (not applicable or already covered): briefly note why excluded categories were dropped (e.g. no Sidekiq, already covered by `strong_migrations`, `brakeman`, or `rubocop-rails`).

Ask the user which recipes to install.

## Step 3: Install and adapt selected recipes

For each approved recipe:

1. Get the recipe:
   - If working inside or alongside a local `awesome-custom-cops` checkout, read `recipes/<category>/<name>/cop.rb` and `cop_spec.rb`.
   - Otherwise, fetch the recipe from `https://github.com/ken3ypa/awesome-custom-cops/tree/main/recipes/<category>/<name>` or implement the pattern described in `references/catalog.md`.
2. Adapt to the target project:
   - Rename `module Custom` to match the repository's existing custom cop namespace (keep `Custom` if none exists).
   - Place the cop and its spec in the repository's existing custom cop paths (default: `lib/rubocop/cop/<namespace>/<name>.rb` and `spec/rubocop/cop/<namespace>/<name>_spec.rb`).
   - Adjust `MSG`, `Include:`, `Exclude:`, and domain method names (`ApplicationWorker`, `execute` vs `call`, `Time.zone.now` vs `Time.current`) to fit the codebase.
   - Wire it up in `.rubocop.yml` with `require:` (or the project's existing loader).
3. Verify:
   - Run the new cop's spec (`bundle exec rspec <spec_path>`).
   - Run `bundle exec rubocop --only <Department>/<CopName>` against the repository.
   - If pre-existing offenses appear, report the count and offer to fix them now or freeze existing files using the repo's convention (either `.rubocop_todo.yml` or a dedicated `.rubocop_<rule>.yml` loaded via `inherit_from:` + `inherit_mode: merge: [Exclude]`) so new code is checked right away.
