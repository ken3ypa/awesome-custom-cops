# Avoid `connection.execute` for Read Queries

## Why

In Rails applications using primary/replica database routing, `connection.execute` bypasses read-only routing and sends queries directly to the primary database node. Using `connection.select_all` (or standard ActiveRecord query methods) allows reads to hit replicas safely.

## Examples

```ruby
# bad
ActiveRecord::Base.connection.execute("SELECT * FROM reports")

# good
ActiveRecord::Base.connection.select_all("SELECT * FROM reports")
```

## Setup

1. Copy [`cop.rb`](cop.rb) to `lib/rubocop/cop/custom/avoid_connection_execute_for_reads.rb`.
2. Enable it in `.rubocop.yml`:

```yaml
require:
  - ./lib/rubocop/cop/custom/avoid_connection_execute_for_reads

Custom/AvoidConnectionExecuteForReads:
  Enabled: true
  Include:
    - app/**/*.rb
    - lib/**/*.rb
```

## Customization ideas

- Remove the `SELECT_SQL` check if you want to ban `connection.execute` entirely outside `db/migrate/`.
- Handle interpolated `dstr` SQL strings in addition to plain `str` literals.

## Inspired by

- GitLab [`Database/AvoidUsingConnectionExecute`](https://gitlab.com/gitlab-org/gitlab/-/blob/ded4536ee0439c9d9c0f1640be83f7b7b671a756/rubocop/cop/database/avoid_using_connection_execute.rb)
