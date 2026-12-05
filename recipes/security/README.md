# Security & Safety Recipes

Custom cops that block insecure defaults, weak cryptography, and thread-unsafe calls in production Ruby code.

## Recipes

| Recipe | What it prevents | Code |
|---|---|---|
| [`no_tls_verification_bypass`](no_tls_verification_bypass/) | Disabling TLS certificate or hostname verification (`VERIFY_NONE`, `verify: false`) | [`cop.rb`](no_tls_verification_bypass/cop.rb) · [`cop_spec.rb`](no_tls_verification_bypass/cop_spec.rb) |

## Ideas welcome (open for PRs)

- Flag weak hash algorithms such as MD5 / SHA-1 (inspired by GitHub [`GitHub/InsecureHashAlgorithm`](https://github.com/github/rubocop-github/blob/c73612fa0d6b9ff0e07c209d8a957abe995ed285/lib/rubocop/cop/github/insecure_hash_algorithm.rb))
- Discourage `Object#send` with dynamic method names (inspired by GitHub [`GitHub/AvoidObjectSendWithDynamicMethod`](https://github.com/github/rubocop-github/blob/c73612fa0d6b9ff0e07c209d8a957abe995ed285/lib/rubocop/cop/github/avoid_object_send_with_dynamic_method.rb))
- Forbid thread-unsafe `Dir.chdir` in multi-threaded apps (inspired by Discourse [`Discourse/NoChdir`](https://github.com/discourse/rubocop-discourse/blob/cf2d4fbb473b0f23bb805c851a1868d53957488d/lib/rubocop/cop/discourse/no_chdir.rb))
