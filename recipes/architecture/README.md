# Architecture Recipes

Custom cops that guard service-object boundaries, package interfaces, and team-specific design conventions.

## Recipes

| Recipe | What it prevents | Code |
|---|---|---|
| [`single_public_method_service`](single_public_method_service/) | Service objects accumulating extra public methods and turning into utility bags | [`cop.rb`](single_public_method_service/cop.rb) · [`spec`](single_public_method_service/cop_spec.rb) |

## Ideas welcome (open for PRs)

- Enforce pack root namespaces & documented public APIs in modular monoliths (inspired by [`rubyatscale/rubocop-packs`](https://github.com/rubyatscale/rubocop-packs))
- Forbid calling ActiveRecord models directly from controllers (requiring service/query layers)
