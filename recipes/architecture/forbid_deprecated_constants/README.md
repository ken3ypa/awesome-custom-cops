# Forbid deprecated constants

## Why

When retiring an old class, module, or API client across a large Rails codebase, you often cannot remove all call sites in a single pull request. Listing the constant in `DeprecatedConstants` and freezing current call sites in a separate exclude file guarantees no new references sneak in while cleanup is underway.

## Examples

```ruby
# bad
LegacyMailer.welcome(user).deliver_later

# good
AccountMailer.welcome(user).deliver_later
```

## Setup

1. Copy [`cop.rb`](cop.rb) to `lib/rubocop/cop/custom/forbid_deprecated_constants.rb`.
2. Configure `DeprecatedConstants` in `.rubocop.yml`:

```yaml
require:
  - ./lib/rubocop/cop/custom/forbid_deprecated_constants

Custom/ForbidDeprecatedConstants:
  Enabled: true
  DeprecatedConstants:
    LegacyMailer: AccountMailer
    Billing::OldClient: ""
  Exclude:
    - app/services/legacy_signup_service.rb
```

## Customization

- Keep the existing `Exclude:` list in a dedicated `.rubocop_deprecated_constants.yml` included via `inherit_from:` so remaining call sites stay visible and separate from `.rubocop_todo.yml`.
- Skip class/module definition headers (`node.parent&.class_type?`) if you want to allow the deprecated class file itself without adding it to `Exclude:`.
