# Forbid inheriting from legacy superclasses

## Why

During a long-running migration away from an old base class (such as `LegacyBaseController` or `OldServiceBase`), telling people in Slack or docs not to inherit from it rarely stops new subclasses from appearing. Freezing existing files in a dedicated exclude list and blocking new subclasses in CI stops the legacy hierarchy from growing while you migrate existing callers one by one.

## Examples

```ruby
# bad
class ReportsController < LegacyBaseController
end

# good
class ReportsController < ApplicationController
end
```

## Setup

1. Copy [`cop.rb`](cop.rb) to `lib/rubocop/cop/custom/forbid_legacy_superclass.rb`.
2. Configure `ForbiddenSuperclasses` in `.rubocop.yml`:

```yaml
require:
  - ./lib/rubocop/cop/custom/forbid_legacy_superclass

Custom/ForbidLegacySuperclass:
  Enabled: true
  ForbiddenSuperclasses:
    - LegacyBaseController
    - OldApiController
  Exclude:
    - app/controllers/existing_legacy_controller.rb
```

## Customization

- Store the existing `Exclude:` entries in a separate `.rubocop_legacy_superclass.yml` loaded via `inherit_from:` so migration progress is easy to track in git diffs.
- Accept a hash mapping (`LegacyBaseController: ApplicationController`) if you want `MSG` to name the exact replacement per superclass.
