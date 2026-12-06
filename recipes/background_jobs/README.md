# Background Job Recipes

Custom cops for Sidekiq and ActiveJob argument safety and retry declarations.

## Recipes

| Recipe | What it catches | Code |
|---|---|---|
| [`no_keyword_args_in_sidekiq_worker`](no_keyword_args_in_sidekiq_worker/) | Keyword arguments in `perform` that fail after JSON serialization | [`cop.rb`](no_keyword_args_in_sidekiq_worker/cop.rb) · [`spec`](no_keyword_args_in_sidekiq_worker/cop_spec.rb) |
| [`require_idempotent_worker`](require_idempotent_worker/) | Sidekiq workers missing an explicit `idempotent!` declaration | [`cop.rb`](require_idempotent_worker/cop.rb) · [`spec`](require_idempotent_worker/cop_spec.rb) |

## Ideas welcome

- Disallow passing ActiveRecord model instances directly into `perform_async`
- Require explicit `sidekiq_options queue:` declarations
