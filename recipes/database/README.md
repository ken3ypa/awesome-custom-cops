# Database & Migration Recipes

Custom cops that prevent slow queries, lock-heavy migrations, missing schema documentation, and unintended cascading deletes in ActiveRecord apps.

## Recipes

| Recipe | What it prevents | Code |
|---|---|---|
| [`avoid_destroy_all`](avoid_destroy_all/) | Loading all records into memory and issuing per-row `DELETE` queries | [`cop.rb`](avoid_destroy_all/cop.rb) · [`spec`](avoid_destroy_all/cop_spec.rb) |
| [`avoid_dependent_destroy`](avoid_dependent_destroy/) | Recursive Ruby-level cascading deletes on associations | [`cop.rb`](avoid_dependent_destroy/cop.rb) · [`spec`](avoid_dependent_destroy/cop_spec.rb) |
| [`no_add_reference_in_migrations`](no_add_reference_in_migrations/) | Implicit non-concurrent index locks from `add_reference` / `t.references` | [`cop.rb`](no_add_reference_in_migrations/cop.rb) · [`spec`](no_add_reference_in_migrations/cop_spec.rb) |
| [`avoid_connection_execute_for_reads`](avoid_connection_execute_for_reads/) | Read-only `SELECT` queries accidentally hitting the primary DB instead of replicas | [`cop.rb`](avoid_connection_execute_for_reads/cop.rb) · [`spec`](avoid_connection_execute_for_reads/cop_spec.rb) |
| [`require_column_comment_in_migrations`](require_column_comment_in_migrations/) | Undocumented database columns missing a `comment:` option | [`cop.rb`](require_column_comment_in_migrations/cop.rb) · [`spec`](require_column_comment_in_migrations/cop_spec.rb) |

## Ideas welcome (open for PRs)

- Guard lock-heavy updates against high-traffic tables in migrations (inspired by GitLab [`Migration/UpdateLargeTable`](https://gitlab.com/gitlab-org/gitlab/-/blob/ded4536ee0439c9d9c0f1640be83f7b7b671a756/rubocop/cop/migration/update_large_table.rb))
- Require a test factory when adding a new table (inspired by GitLab [`Migration/EnsureFactoryForTable`](https://gitlab.com/gitlab-org/gitlab/-/blob/ded4536ee0439c9d9c0f1640be83f7b7b671a756/rubocop/cop/migration/ensure_factory_for_table.rb))
