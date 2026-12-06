# Short Imperative Title

## Why

Explain in 1–2 short paragraphs what recurring bug, performance trap, or convention drift this custom cop prevents.

## Examples

```ruby
# bad
foo.legacy_method

# good
foo.preferred_method
```

## Setup

1. Copy [`cop.rb`](cop.rb) to `lib/rubocop/cop/custom/example_rule.rb`.
2. Enable it in `.rubocop.yml`:

```yaml
require:
  - ./lib/rubocop/cop/custom/example_rule

Custom/ExampleRule:
  Enabled: true
  Include:
    - app/**/*.rb
```

## Customization ideas

- Note any project-specific tweaks (scopes, method names, exceptions).

## Inspired by *(optional)*

- Link to a blog post or commit-pinned OSS file if applicable. Omit this section for anonymized private-repo recipes.
