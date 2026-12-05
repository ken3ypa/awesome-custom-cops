# Avoid `add_reference` in Migrations

## Why

ActiveRecord's `add_reference`, `add_belongs_to`, `t.references`, and `t.belongs_to` create an index automatically by default, and that index is **not** created concurrently. On busy PostgreSQL tables, a non-concurrent index blocks writes for the duration of the build.

Forcing developers to write `add_column` + `add_index ..., algorithm: :concurrently` makes lock behavior obvious during code review.

## Examples

```ruby
# bad
add_reference :posts, :author

# good
disable_ddl_transaction!

add_column :posts, :author_id, :bigint
add_index :posts, :author_id, algorithm: :concurrently
```

## Setup

1. Copy [`cop.rb`](cop.rb) to `lib/rubocop/cop/custom/no_add_reference_in_migrations.rb`.
2. Scope it to migration files in `.rubocop.yml`:

```yaml
require:
  - ./lib/rubocop/cop/custom/no_add_reference_in_migrations

Custom/NoAddReferenceInMigrations:
  Enabled: true
  Include:
    - db/migrate/**/*.rb
```

## Customization ideas

- Allow `t.references` inside `create_table` blocks (where the table is brand new and empty) while still blocking `add_reference` and `change_table` blocks.

## Inspired by

- Discourse [`Discourse/NoAddReferenceActiveRecordMigrations`](https://github.com/discourse/rubocop-discourse/blob/cf2d4fbb473b0f23bb805c851a1868d53957488d/lib/rubocop/cop/discourse/no_add_reference_active_record_migrations.rb)
