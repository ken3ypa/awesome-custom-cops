# Forbid broad `rescue StandardError` without re-raising

## Why

Standard RuboCop's `Lint/SuppressedException` only catches *empty* `rescue` blocks, and `Style/RescueStandardError` only formats implicit vs. explicit `StandardError`. Neither stops a handler like `rescue StandardError => e; logger.error(e); nil`, which silently masks `NoMethodError`, `TypeError`, or schema bugs as normal fallback returns (and shows up frequently in AI-generated code).

Requiring either a specific exception class or an explicit re-raise (`raise` / `fail`) forces callers to handle expected failures without hiding bugs.

## Examples

```ruby
# bad
begin
  fetch_invoice
rescue StandardError => e
  Rails.logger.error(e.message)
  nil
end

# good
begin
  fetch_invoice
rescue Net::ReadTimeout => e
  Rails.logger.error(e.message)
  nil
end

# good (cleanup/logging then re-raise)
begin
  fetch_invoice
rescue StandardError => e
  Rails.logger.error(e.message)
  raise
end
```

## Setup

1. Copy [`cop.rb`](cop.rb) to `lib/rubocop/cop/custom/forbid_broad_rescue.rb`.
2. Enable it in `.rubocop.yml`:

```yaml
require:
  - ./lib/rubocop/cop/custom/forbid_broad_rescue

Custom/ForbidBroadRescue:
  Enabled: true
  Exclude:
    - spec/**/*
```

## Customization

- If your codebase has a standard error-reporting wrapper (such as `ErrorTracker.capture(e)`), allow `rescue StandardError` in top-level job or controller boundaries via `Exclude:` or a dedicated `.rubocop_broad_rescue.yml` exclude list.
- Also flag `rescue Exception` if `Lint/RescueException` is not already enabled.
