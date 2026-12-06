# Architecture recipes

Custom cops for service-object conventions, legacy class migrations, and deprecation boundaries.

## Recipes

| Recipe | What it catches | Code |
|---|---|---|
| [`single_public_method_service`](single_public_method_service/) | Extra public methods added to `app/services/` classes beyond `call` | [`cop.rb`](single_public_method_service/cop.rb) · [`spec`](single_public_method_service/cop_spec.rb) |
| [`forbid_legacy_superclass`](forbid_legacy_superclass/) | New classes inheriting from a deprecated base class during migration | [`cop.rb`](forbid_legacy_superclass/cop.rb) · [`spec`](forbid_legacy_superclass/cop_spec.rb) |
| [`forbid_deprecated_constants`](forbid_deprecated_constants/) | New references to deprecated constants slated for removal | [`cop.rb`](forbid_deprecated_constants/cop.rb) · [`spec`](forbid_deprecated_constants/cop_spec.rb) |

## Ideas welcome

- Enforce pack root namespaces and public APIs in Packwerk apps (see [`rubyatscale/rubocop-packs`](https://github.com/rubyatscale/rubocop-packs))
- Keep ActiveRecord model queries out of controllers
