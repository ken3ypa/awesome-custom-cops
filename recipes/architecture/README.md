# Architecture Recipes

Custom cops for service-object conventions and module boundaries.

## Recipes

| Recipe | What it catches | Code |
|---|---|---|
| [`single_public_method_service`](single_public_method_service/) | Extra public methods added to `app/services/` classes beyond `call` | [`cop.rb`](single_public_method_service/cop.rb) · [`spec`](single_public_method_service/cop_spec.rb) |

## Ideas welcome

- Enforce pack root namespaces and public APIs in Packwerk apps (see [`rubyatscale/rubocop-packs`](https://github.com/rubyatscale/rubocop-packs))
- Keep ActiveRecord model queries out of controllers
