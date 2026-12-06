# Security and safety recipes

Custom cops that catch broad rescues, disabled TLS checks, weak hash algorithms, dynamic `send`, and thread-unsafe calls.

## Recipes

| Recipe | What it catches | Code |
|---|---|---|
| [`forbid_broad_rescue`](forbid_broad_rescue/) | Broad `rescue` / `rescue StandardError` swallowing bugs without re-raising | [`cop.rb`](forbid_broad_rescue/cop.rb) · [`spec`](forbid_broad_rescue/cop_spec.rb) |
| [`no_tls_verification_bypass`](no_tls_verification_bypass/) | `OpenSSL::SSL::VERIFY_NONE` or `verify: false` left in code | [`cop.rb`](no_tls_verification_bypass/cop.rb) · [`spec`](no_tls_verification_bypass/cop_spec.rb) |
| [`insecure_hash_algorithm`](insecure_hash_algorithm/) | Accidental MD5 or SHA-1 usage | [`cop.rb`](insecure_hash_algorithm/cop.rb) · [`spec`](insecure_hash_algorithm/cop_spec.rb) |
| [`avoid_dynamic_send`](avoid_dynamic_send/) | Runtime-computed `send` / `public_send` method names | [`cop.rb`](avoid_dynamic_send/cop.rb) · [`spec`](avoid_dynamic_send/cop_spec.rb) |
| [`no_dir_chdir`](no_dir_chdir/) | Process-global `Dir.chdir` calls under Puma or Sidekiq | [`cop.rb`](no_dir_chdir/cop.rb) · [`spec`](no_dir_chdir/cop_spec.rb) |
