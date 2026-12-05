# Background Job Recipes

Custom cops that catch serialization footguns and retry hazards in Sidekiq / ActiveJob workers before jobs reach production.

## Recipes

| Recipe | What it prevents | Code |
|---|---|---|
| [`no_keyword_args_in_sidekiq_worker`](no_keyword_args_in_sidekiq_worker/) | Keyword arguments in `perform` breaking after Sidekiq JSON serialization | [`cop.rb`](no_keyword_args_in_sidekiq_worker/cop.rb) · [`spec`](no_keyword_args_in_sidekiq_worker/cop_spec.rb) |
| [`require_idempotent_worker`](require_idempotent_worker/) | Shipping background workers without explicit idempotency/retry review | [`cop.rb`](require_idempotent_worker/cop.rb) · [`spec`](require_idempotent_worker/cop_spec.rb) |

## Ideas welcome (open for PRs)

- Disallow passing ActiveRecord model instances directly into `perform_async`
- Enforce explicit `sidekiq_options queue:` declarations
