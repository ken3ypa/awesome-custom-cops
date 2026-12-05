# Security & Safety Recipes

Custom cops that block insecure defaults, weak cryptography, dynamic dispatch hazards, and thread-unsafe calls in production Ruby code.

## Recipes

| Recipe | What it prevents | Code |
|---|---|---|
| [`no_tls_verification_bypass`](no_tls_verification_bypass/) | Disabling TLS certificate or hostname verification (`VERIFY_NONE`, `verify: false`) | [`cop.rb`](no_tls_verification_bypass/cop.rb) · [`spec`](no_tls_verification_bypass/cop_spec.rb) |
| [`insecure_hash_algorithm`](insecure_hash_algorithm/) | Accidental use of cryptographically broken MD5 / SHA-1 hashes | [`cop.rb`](insecure_hash_algorithm/cop.rb) · [`spec`](insecure_hash_algorithm/cop_spec.rb) |
| [`avoid_dynamic_send`](avoid_dynamic_send/) | Runtime-computed `send` / `public_send` method names | [`cop.rb`](avoid_dynamic_send/cop.rb) · [`spec`](avoid_dynamic_send/cop_spec.rb) |
| [`no_dir_chdir`](no_dir_chdir/) | Thread-unsafe process-global `Dir.chdir` calls under Puma / Sidekiq | [`cop.rb`](no_dir_chdir/cop.rb) · [`spec`](no_dir_chdir/cop_spec.rb) |
