# Require `comment:` on Migration Columns

## Why

In growing Rails applications, column names alone often lose context over time (`status`, `kind`, `flag`, `code`). Requiring a `comment:` option on `add_column` and `create_table` column definitions keeps schema documentation right inside `db/schema.rb` and database metadata—and avoids reviewers having to repeatedly ask "please add a column comment."

## Examples

```ruby
# bad
add_column :users, :role, :string, null: false

create_table :users do |t|
  t.string :email, null: false
end

# good
add_column :users, :role, :string, null: false, comment: "Authorization role"

create_table :users do |t|
  t.string :email, null: false, comment: "Login email address"
  t.timestamps
end
```

## Setup

1. Copy [`cop.rb`](cop.rb) to `lib/rubocop/cop/custom/require_column_comment_in_migrations.rb`.
2. Scope it to migration files in `.rubocop.yml`:

```yaml
require:
  - ./lib/rubocop/cop/custom/require_column_comment_in_migrations

Custom/RequireColumnCommentInMigrations:
  Enabled: true
  Include:
    - db/migrate/**/*.rb
```

## Customization ideas

- Require a non-empty string (`(str !empty?)`) so `comment: ""` is also rejected.
- Add `:create_table` to also require table-level comments.
