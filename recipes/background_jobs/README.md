# Background Job Recipes

Custom cops that catch serialization footguns and retry hazards in Sidekiq / ActiveJob workers before jobs reach production.

## Recipes

| Recipe | What it prevents | Code |
|---|---|---|
| [`no_keyword_args_in_sidekiq_worker`](no_keyword_args_in_sidekiq_worker/) | Keyword arguments in `perform` breaking after Sidekiq JSON serialization | [`cop.rb`](no_keyword_args_in_sidekiq_worker/cop.rb) · [`cop_spec.rb`](no_keyword_args_in_sidekiq_worker/cop_spec.rb) |

## Ideas welcome (open for PRs)

- Require explicit idempotency declarations on workers (inspired by GitLab [`Scalability/IdempotentWorker`](https://gitlab.com/gitlab-org/gitlab/-/blob/ded4536ee0439c9d9c0f1640be83f7b7b671a756/rubocop/cop/scalability/idempotent_worker.rb))
- Disallow passing ActiveRecord model instances directly into `perform_async`
