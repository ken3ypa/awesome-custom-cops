# Database & Migration Recipes

Custom cops that prevent slow queries, lock-heavy migrations, and unintended cascading deletes in ActiveRecord apps.

## Recipes

| Recipe | What it prevents | Code |
|---|---|---|
| [`avoid_destroy_all`](avoid_destroy_all/) | Loading all records into memory and issuing per-row `DELETE` queries | [`cop.rb`](avoid_destroy_all/cop.rb) · [`cop_spec.rb`](avoid_destroy_all/cop_spec.rb) |
| [`avoid_dependent_destroy`](avoid_dependent_destroy/) | Recursive Ruby-level cascading deletes on associations | [`cop.rb`](avoid_dependent_destroy/cop.rb) · [`cop_spec.rb`](avoid_dependent_destroy/cop_spec.rb) |

## Ideas welcome (open for PRs)

- Avoid `add_reference` / `t.references` non-concurrent index magic in migrations (inspired by Discourse [`Discourse/NoAddReferenceActiveRecordMigrations`](https://github.com/discourse/rubocop-discourse/blob/cf2d4fbb473b0f23bb805c851a1868d53957488d/lib/rubocop/cop/discourse/no_add_reference_active_record_migrations.rb))
- Avoid `connection.execute` for read-only queries in primary/replica setups (inspired by GitLab [`Database/AvoidUsingConnectionExecute`](https://gitlab.com/gitlab-org/gitlab/-/blob/ded4536ee0439c9d9c0f1640be83f7b7b671a756/rubocop/cop/database/avoid_using_connection_execute.rb))
- Guard lock-heavy updates against high-traffic tables in migrations (inspired by GitLab [`Migration/UpdateLargeTable`](https://gitlab.com/gitlab-org/gitlab/-/blob/ded4536ee0439c9d9c0f1640be83f7b7b671a756/rubocop/cop/migration/update_large_table.rb))
- Require a test factory when adding a new table (inspired by GitLab [`Migration/EnsureFactoryForTable`](https://gitlab.com/gitlab-org/gitlab/-/blob/ded4536ee0439c9d9c0f1640be83f7b7b671a756/rubocop/cop/migration/ensure_factory_for_table.rb))
