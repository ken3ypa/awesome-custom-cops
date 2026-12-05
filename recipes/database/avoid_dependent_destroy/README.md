# Avoid `dependent: :destroy`

## Why

Association-level `dependent: :destroy` instantiates every child record in Ruby and cascades through callbacks recursively. As parent records accumulate thousands of children, deleting a single record can time out requests or hold long transactions.

Blocking `dependent: :destroy` encourages teams to use database foreign keys (`on_delete: :cascade` / `:nullify`), `dependent: :delete_all`, or explicit background deletion jobs.

## Examples

```ruby
# bad
class Post < ApplicationRecord
  has_many :comments, dependent: :destroy
end

# good
class Post < ApplicationRecord
  has_many :comments # backed by FK constraint or async cleanup
end
```

## Setup

1. Copy [`cop.rb`](cop.rb) to `lib/rubocop/cop/custom/avoid_dependent_destroy.rb`.
2. Enable it in `.rubocop.yml`:

```yaml
require:
  - ./lib/rubocop/cop/custom/avoid_dependent_destroy

Custom/AvoidDependentDestroy:
  Enabled: true
  Include:
    - app/models/**/*.rb
```

## Customization ideas

- Expand `(sym :destroy)` to `{(sym :destroy) (sym :destroy_async)}` if you also want to avoid `destroy_async`.
- Add `Exclude:` entries for small, bounded associations where callbacks are intentional.

## Inspired by

- GitLab [`Cop/ActiveRecordDependent`](https://gitlab.com/gitlab-org/gitlab/-/blob/ded4536ee0439c9d9c0f1640be83f7b7b671a756/rubocop/cop/active_record_dependent.rb)
