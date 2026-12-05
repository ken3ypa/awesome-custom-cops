---
name: adopt-custom-cop
description: >-
  Audit a Ruby or Rails repository against the Awesome Custom Cops recipe catalog,
  recommend high-value custom RuboCop cops backed by concrete findings from the
  codebase, and install adapted cop.rb + RSpec + .rubocop.yml configuration.
  Use when the user asks to find custom cops suited to their current project,
  audit their Rails app for missing RuboCop guardrails, or adopt a recipe from
  awesome-custom-cops.
---

# Adopt Custom Cops

Inspect the current Ruby / Rails repository, identify which custom RuboCop recipes from `awesome-custom-cops` would provide the highest signal for this codebase, and—once the user chooses—install and adapt them cleanly to match local conventions.

## Principles

- **Ground every recommendation in actual repository signals** (Gemfile dependencies, directory layout, existing `.rubocop.yml`, and real code patterns). Never recommend a Sidekiq cop if the repo does not use Sidekiq, or a duplicate of a rule already enabled.
- **Ask before modifying files** when running an audit/recommendation pass. Present a short ranked shortlist first and let the user pick which recipes to adopt.
- **Adapt to local conventions**: match the repository's existing custom cop directory, Ruby namespace, RuboCop loading mechanism (`plugins:` vs `require:`), and test framework (RSpec vs Minitest).

---

## Step 1: Inspect the Target Repository

Gather the following facts before recommending anything:

1. **Stack & gems** (`Gemfile` / `Gemfile.lock`):
   - Rails / ActiveRecord? PostgreSQL vs MySQL?
   - Background jobs: Sidekiq (`sidekiq`), Solid Queue, GoodJob?
   - Tests: RSpec (`rspec-rails`), FactoryBot (`factory_bot`), Minitest?
   - RuboCop version and existing extensions (`rubocop-rails`, `rubocop-rspec`, `rubocop-performance`, etc.).
2. **Existing RuboCop conventions** (`.rubocop.yml`, `.rubocop_todo.yml`):
   - Where do existing custom cops live (e.g., `lib/rubocop/cop/`, `rubocop/cop/`, `spec/rubocop/cop/`)?
   - What namespace do they use (e.g., `Custom/`, `MyApp/`, `Cop/`)?
   - Are cops already covering any of the catalog patterns?
3. **Codebase signals** (quick grep / directory checks using `references/catalog.md`):
   - Read `references/catalog.md` in this skill directory for all recipes, stack prerequisites, and quick search heuristics.
   - Check which directories exist (`db/migrate/`, `app/workers/`, `app/services/`, `app/controllers/`, `spec/migrations/`) and count concrete occurrences of risky patterns (e.g., `.destroy_all`, `dependent: :destroy`, `sleep`, `VERIFY_NONE`, `add_reference`, `Dir.chdir`, `Time.new`).

---

## Step 2: Present a Ranked Recommendation Shortlist

Present 3–6 high-signal candidates grouped clearly:

- **High priority (real matches found now)**: Recipes where you found actual occurrences in the codebase—include the file count / 1–2 concrete example paths.
- **Preventive guardrails (0 current hits, cheap to enable now)**: Recipes that match the project's stack and can be turned on immediately with zero cleanup cost.
- **Skipped (not applicable or already covered)**: Briefly mention why irrelevant categories were excluded (e.g., no Sidekiq, already enforced by an existing cop).

Ask the user which recipes they want to install.

---

## Step 3: Install and Adapt Selected Recipes

For each recipe the user approves:

1. **Obtain the recipe**:
   - If working inside or alongside a local `awesome-custom-cops` checkout, read `recipes/<category>/<name>/cop.rb` and `cop_spec.rb`.
   - Otherwise, fetch the recipe from `https://github.com/ken3ypa/awesome-custom-cops/tree/main/recipes/<category>/<name>` or implement the clean pattern described in `references/catalog.md`.
2. **Adapt to the target project**:
   - Rename `module Custom` to match the repository's existing custom cop namespace (keep `Custom` if none exists).
   - Place the cop in the repository's convention (default: `lib/rubocop/cop/<namespace>/<name>.rb`) and its spec under `spec/rubocop/cop/<namespace>/<name>_spec.rb` (or Minitest equivalent).
   - Tailor `MSG`, `Include:`, `Exclude:`, and domain method names (e.g., `ApplicationWorker`, `execute` vs `call`, `Time.zone.now` vs `Time.current`) to fit the codebase.
   - Wire up `.rubocop.yml` using `require:` (or the project's existing loader).
3. **Verify**:
   - Run the new cop's spec (`bundle exec rspec <spec_path>`).
   - Run `bundle exec rubocop --only <Department>/<CopName>` against the repository.
   - If pre-existing offenses are found, report the count and offer to either fix them now or freeze existing files via `.rubocop_todo.yml` / `Exclude:` so only *new* code is blocked.
