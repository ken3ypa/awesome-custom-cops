# Require Literal Template Paths in `render`

## Why

Interpolated or variable template names like `render "widgets/#{kind}"` hide view dependencies from `git grep` and static dead-code checks, making template refactors risky and occasionally causing silent `MissingTemplate` errors.

Requiring string or symbol literals keeps every template reference statically searchable.

## Examples

```ruby
# bad
render "widgets/#{kind}"
render partial: dynamic_partial

# good
case kind
when :chart then render "widgets/chart"
when :table then render "widgets/table"
end
```

## Setup

1. Copy [`cop.rb`](cop.rb) to `lib/rubocop/cop/custom/require_literal_render_path.rb`.
2. Scope it to controllers (and ViewComponent / helpers if desired) in `.rubocop.yml`:

```yaml
require:
  - ./lib/rubocop/cop/custom/require_literal_render_path

Custom/RequireLiteralRenderPath:
  Enabled: true
  Include:
    - app/controllers/**/*.rb
```

## Customization ideas

- If your controllers render ViewComponent instances (`render MyComponent.new(...)`) or Rails implicit object partials (`render @post`), allow `send` / `ivar` nodes as appropriate before flagging `first_arg`.

## Inspired by

- GitHub [`GitHub/RailsControllerRenderLiteral`](https://github.com/github/rubocop-github/blob/c73612fa0d6b9ff0e07c209d8a957abe995ed285/lib/rubocop/cop/github/rails_controller_render_literal.rb)
- GitHub [`GitHub/RailsViewRenderLiteral`](https://github.com/github/rubocop-github/blob/c73612fa0d6b9ff0e07c209d8a957abe995ed285/lib/rubocop/cop/github/rails_view_render_literal.rb)
