# Forbid FactoryBot in Migration Specs

## Why

Migration specs test schema and data transitions at a specific point in history. FactoryBot factories always reflect the *latest* ActiveRecord models, validations, and associations, so using `create(:user)` inside a migration spec causes old tests to break whenever models change later.

Blocking FactoryBot in `spec/migrations/` keeps migration tests isolated using anonymous `ActiveRecord::Base` table helpers.

## Examples

```ruby
# bad (in spec/migrations/)
user = create(:user)

# good
users = table(:users)
users.create!(email: "a@example.com")
```

## Setup

1. Copy [`cop.rb`](cop.rb) to `lib/rubocop/cop/custom/no_factory_bot_in_migration_specs.rb`.
2. Scope it strictly to migration specs in `.rubocop.yml`:

```yaml
require:
  - ./lib/rubocop/cop/custom/no_factory_bot_in_migration_specs

Custom/NoFactoryBotInMigrationSpecs:
  Enabled: true
  Include:
    - spec/migrations/**/*_spec.rb
```

## Customization ideas

- Adjust `Include:` if your project keeps data migration tests under `spec/lib/tasks/` or `spec/data_migrations/`.
- Replace `FactoryBot` with `Fabricate` if your app uses Fabrication.

## Inspired by

- GitLab [`RSpec/FactoriesInMigrationSpecs`](https://gitlab.com/gitlab-org/gitlab/-/blob/ded4536ee0439c9d9c0f1640be83f7b7b671a756/rubocop/cop/rspec/factories_in_migration_specs.rb)
