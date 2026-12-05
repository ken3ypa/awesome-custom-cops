# Avoid `destroy_all`

## Why

Calling `destroy_all` loads every matching ActiveRecord object into memory and executes a separate `DELETE` statement (plus callbacks) per row. On large tables this causes slow requests, memory spikes, and lock contention.

Flagging `destroy_all` nudges developers toward `delete_all` or batched background deletion, while leaving an explicit `# rubocop:disable` escape hatch when callbacks are truly required.

## Examples

```ruby
# bad
Session.where("expires_at < ?", Time.current).destroy_all

# good
Session.where("expires_at < ?", Time.current).delete_all
```

## Setup

1. Copy [`cop.rb`](cop.rb) to `lib/rubocop/cop/custom/avoid_destroy_all.rb` (and optionally [`cop_spec.rb`](cop_spec.rb) to your spec suite).
2. Enable it in `.rubocop.yml`:

```yaml
require:
  - ./lib/rubocop/cop/custom/avoid_destroy_all

Custom/AvoidDestroyAll:
  Enabled: true
  Include:
    - app/**/*.rb
    - lib/**/*.rb
```

## Customization ideas

- Restrict to `app/models/` and `app/services/` if tests legitimately call `destroy_all`.
- Suggest an internal batch-deletion helper in `MSG`.

## Inspired by

- GitLab [`Cop/DestroyAll`](https://gitlab.com/gitlab-org/gitlab/-/blob/ded4536ee0439c9d9c0f1640be83f7b7b671a756/rubocop/cop/destroy_all.rb)
