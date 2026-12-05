# Forbid Keyword Arguments in Sidekiq Workers

## Why

Sidekiq serializes job arguments into Redis as JSON arrays. JSON does not distinguish Ruby symbols from strings, so passing a hash to a `perform` method that expects keyword arguments raises `ArgumentError` when the job executes.

Catching keyword arguments statically prevents bugs that unit tests calling `Worker.new.perform(user_id: 1)` directly often miss.

## Examples

```ruby
# bad
class SyncWorker
  include Sidekiq::Job

  def perform(user_id:, force: false)
  end
end

# good
class SyncWorker
  include Sidekiq::Job

  def perform(user_id, options = {})
  end
end
```

## Setup

1. Copy [`cop.rb`](cop.rb) to `lib/rubocop/cop/custom/no_keyword_args_in_sidekiq_worker.rb`.
2. Enable it in `.rubocop.yml`:

```yaml
require:
  - ./lib/rubocop/cop/custom/no_keyword_args_in_sidekiq_worker

Custom/NoKeywordArgsInSidekiqWorker:
  Enabled: true
  Include:
    - app/workers/**/*.rb
    - app/jobs/**/*.rb
```

## Customization ideas

- If your workers inherit from a base class (such as `ApplicationWorker`) instead of including `Sidekiq::Job`, update `includes_sidekiq?` or scope purely via `Include:`.

## Inspired by

- GitLab [`Cop/AvoidKeywordArgumentsInSidekiqWorkers`](https://gitlab.com/gitlab-org/gitlab/-/blob/ded4536ee0439c9d9c0f1640be83f7b7b671a756/rubocop/cop/avoid_keyword_arguments_in_sidekiq_workers.rb)
