# Rails Views, Controllers & Time Recipes

Custom cops that enforce timezone safety, statically searchable views, and Rails conventions beyond `rubocop-rails`.

## Recipes

| Recipe | What it prevents | Code |
|---|---|---|
| [`no_time_new_without_args`](no_time_new_without_args/) *(AutoCorrect)* | Bare `Time.new` using OS local time instead of `Time.current` | [`cop.rb`](no_time_new_without_args/cop.rb) · [`spec`](no_time_new_without_args/cop_spec.rb) |
| [`require_literal_render_path`](require_literal_render_path/) | Dynamic `render` template/partial paths that break grepability and static checks | [`cop.rb`](require_literal_render_path/cop.rb) · [`spec`](require_literal_render_path/cop_spec.rb) |

## Ideas welcome (open for PRs)

- Verify that rendered template/partial files exist on disk (inspired by GitHub [`GitHub/RailsControllerRenderPathsExist`](https://github.com/github/rubocop-github/blob/c73612fa0d6b9ff0e07c209d8a957abe995ed285/lib/rubocop/cop/github/rails_controller_render_paths_exist.rb))
- Enforce shorthand controller `render "orders/show"` syntax (inspired by GitHub [`GitHub/RailsControllerRenderShorthand`](https://github.com/github/rubocop-github/blob/c73612fa0d6b9ff0e07c209d8a957abe995ed285/lib/rubocop/cop/github/rails_controller_render_shorthand.rb))
