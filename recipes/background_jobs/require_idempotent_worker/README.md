# Require Explicit `idempotent!` on Background Workers

## Why

Background jobs can be retried after network failures, worker crashes, or deploys. Requiring every Sidekiq worker to explicitly declare `idempotent!` (or opt out with a `# rubocop:disable` comment explaining why) forces authors and reviewers to think through retry safety before merging.

## Examples

```ruby
# bad
class InvoiceSyncWorker
  include Sidekiq::Job

  def perform(invoice_id)
  end
end

# good
class InvoiceSyncWorker
  include Sidekiq::Job

  idempotent!

  def perform(invoice_id)
  end
end
```

## Setup

1. Copy [`cop.rb`](cop.rb) to `lib/rubocop/cop/custom/require_idempotent_worker.rb`.
2. Enable it in `.rubocop.yml`:

```yaml
require:
  - ./lib/rubocop/cop/custom/require_idempotent_worker

Custom/RequireIdempotentWorker:
  Enabled: true
  Include:
    - app/workers/**/*.rb
```

## Customization ideas

- Swap `:idempotent!` for your team's own worker DSL macro (e.g., `sidekiq_options retry: ...`, `deduplicate`, or `queue_as`).

## Inspired by

- GitLab [`Scalability/IdempotentWorker`](https://gitlab.com/gitlab-org/gitlab/-/blob/ded4536ee0439c9d9c0f1640be83f7b7b671a756/rubocop/cop/scalability/idempotent_worker.rb)
