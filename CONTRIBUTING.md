# Contributing

Pull requests and recipe ideas are welcome. You do not need a public source repository to contribute: anonymized cops from private company repos are the whole point of this collection.

## What belongs here

- A cop that catches a concrete, recurring mistake (unsafe migrations, background job bugs, security slip-ups, flaky tests, etc.).
- Short, readable code (roughly 15 to 60 lines) that someone can copy and modify quickly.
- RSpec tests covering both offenses and non-offenses.

## Private repos vs. blog posts

- From a private repo: replace company-specific model and method names with generic ones (`User`, `Order`, `Post`). No external link needed.
- From a blog post or OSS repo: write a clean, minimal implementation in your own words instead of pasting copyrighted code verbatim, and credit the source under `## Inspired by`.

## Adding a recipe

Start from [`template/recipe/`](template/recipe/):

```bash
cp -r template/recipe recipes/<category>/<recipe_name>
```

Each recipe folder has three files:

```text
recipes/<category>/<recipe_name>/
├── README.md      # Why, Examples, Setup, Customization ideas, Inspired by (optional)
├── cop.rb         # RuboCop::Cop::Custom::<CopName> < Base
└── cop_spec.rb    # RSpec using `require_relative "cop"` and `:config`
```

Then add a row to:
1. `recipes/<category>/README.md`
2. Root `README.md`
3. `skills/adopt-custom-cop/references/catalog.md`

`bundle exec rspec` checks that all three stay in sync.

## Links

- Pin OSS source links to a full commit SHA or tag rather than `main` or `master`.
- Tag non-English articles with a language code such as `[JP]`.

## Before opening a PR

```bash
bundle exec rspec
bundle exec rubocop
```
