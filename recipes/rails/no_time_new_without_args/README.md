# Replace `Time.new` (Without Args) with `Time.current` *(AutoCorrect)*

## Why

Calling `Time.new` with no arguments returns the server's OS local time rather than Rails's configured `Time.zone`. Passing explicit arguments (like `Time.new(2026, 1, 1)`) is fine, but bare `Time.new` is almost always a bug in timezone-aware Rails apps.

Includes safe **AutoCorrect** (`Time.new` → `Time.current`).

## Examples

```ruby
# bad
now = Time.new

# good
now = Time.current
cutoff = Time.new(2026, 1, 1)
```

## Setup

1. Copy [`cop.rb`](cop.rb) to `lib/rubocop/cop/custom/no_time_new_without_args.rb`.
2. Enable it in `.rubocop.yml`:

```yaml
require:
  - ./lib/rubocop/cop/custom/no_time_new_without_args

Custom/NoTimeNewWithoutArgs:
  Enabled: true
```

## Customization ideas

- Replace `"Time.current"` with `"Time.zone.now"` if your style guide prefers `Time.zone.now`.

## Inspired by

- Discourse [`Discourse/NoTimeNewWithoutArgs`](https://github.com/discourse/rubocop-discourse/blob/cf2d4fbb473b0f23bb805c851a1868d53957488d/lib/rubocop/cop/discourse/no_time_new_without_args.rb)
