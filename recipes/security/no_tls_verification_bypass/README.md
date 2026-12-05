# Forbid Disabling TLS Verification

## Why

Disabling TLS certificate or hostname verification (`OpenSSL::SSL::VERIFY_NONE`, `verify: false`, `verify_peer: false`) is a common local debugging workaround that occasionally leaks into production code, exposing outbound HTTP calls to man-in-the-middle attacks.

A small custom cop catches these bypasses immediately in CI.

## Examples

```ruby
# bad
http.verify_mode = OpenSSL::SSL::VERIFY_NONE
Faraday.new(url, ssl: { verify: false })

# good
http.verify_mode = OpenSSL::SSL::VERIFY_PEER
Faraday.new(url, ssl: { verify: true })
```

## Setup

1. Copy [`cop.rb`](cop.rb) to `lib/rubocop/cop/custom/no_tls_verification_bypass.rb`.
2. Enable it in `.rubocop.yml`:

```yaml
require:
  - ./lib/rubocop/cop/custom/no_tls_verification_bypass

Custom/NoTlsVerificationBypass:
  Enabled: true
  Exclude:
    - spec/**/*
```

## Customization ideas

- Remove `:verify` from `disabled_tls_option?` if unrelated libraries in your codebase pass `verify: false` to non-TLS APIs, or narrow it to `ssl: { verify: false }`.

## Inspired by

- Discourse [`Discourse/NoTlsVerificationBypass`](https://github.com/discourse/rubocop-discourse/blob/cf2d4fbb473b0f23bb805c851a1868d53957488d/lib/rubocop/cop/discourse/no_tls_verification_bypass.rb)
