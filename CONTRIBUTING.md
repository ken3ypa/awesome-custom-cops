# Contributing to Awesome Custom Cops

Contributions are welcome! This repository is built so that teams running **private repositories** can share anonymized custom cop recipes without needing a public source repo, and readers can also turn great patterns from **tech blogs or OSS projects** into clean, runnable recipes.

## What makes a good recipe?

- **Solves a concrete, recurring problem** (migration safety, performance footguns, security hazards, background job bugs, upgrade guards, or flaky tests).
- **Standalone and minimal**: Easy to copy into another app and adapt (typically 15–60 lines of Ruby).
- **Verified by RSpec**: Includes both offense and non-offense examples that pass `bundle exec rspec`.

## Submitting from a private repo or a public blog post

- **From your private repository**: Replace internal class/method names with generic domain names (`User`, `Order`, `Post`, etc.). No external link is required.
- **Inspired by a tech blog or OSS repository**: Write a clean, minimal, original implementation tailored for reuse—do not copy-paste proprietary or copyrighted code verbatim—and credit the original article or commit-pinned source file under `## Inspired by`.

## Recipe structure

Copy the starter scaffold from [`template/recipe/`](template/recipe/):

```bash
cp -r template/recipe recipes/<category>/<recipe_name>
```

Each recipe folder contains:

```text
recipes/<category>/<recipe_name>/
├── README.md      # Why, Examples, Setup (.rubocop.yml), Customization ideas, Inspired by (optional)
├── cop.rb         # RuboCop::Cop::Custom::<CopName> < Base
└── cop_spec.rb    # RSpec using `require_relative "cop"` and `:config`
```

Then add a one-line row to:
1. `recipes/<category>/README.md`
2. The root `README.md` catalog table
3. `skills/adopt-custom-cop/references/catalog.md`

(`bundle exec rspec` enforces that all three stay in sync.)

## Link durability rules (for optional references)

- Pin links to individual OSS files to a **full commit SHA or tag** instead of `main` / `master`.
- Tag non-English articles with a language marker such as `[JP]`.

## Verification

Before opening a pull request, run:

```bash
bundle exec rspec
bundle exec rubocop
```
