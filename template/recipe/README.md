# Short Imperative Title

## Why

Explain in a few sentences what bug or review headache this cop prevents.

## Examples

```ruby
# bad
foo.legacy_method

# good
foo.preferred_method
```

## Setup

1. Copy [`cop.rb`](cop.rb) to `lib/rubocop/cop/custom/example_rule.rb`.
2. Add it to `.rubocop.yml`:

```yaml
require:
  - ./lib/rubocop/cop/custom/example_rule

Custom/ExampleRule:
  Enabled: true
  Include:
    - app/**/*.rb
```

## Customization

- Note common tweaks (paths, method names, exceptions).

## Inspired by *(optional)*

- Link to a blog post or commit-pinned OSS file if applicable. Delete this section for anonymized private-repo recipes.
