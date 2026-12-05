# Flag Insecure Hash Algorithms (MD5 / SHA-1)

## Why

MD5 and SHA-1 are cryptographically broken and should not be used for tokens, signatures, or integrity checks. Flagging them in CI catches accidental usage while still letting legitimate non-cryptographic uses (such as legacy checksums) opt out explicitly with a comment.

## Examples

```ruby
# bad
Digest::MD5.hexdigest(payload)
OpenSSL::Digest.new("SHA1")

# good
Digest::SHA256.hexdigest(payload)
```

## Setup

1. Copy [`cop.rb`](cop.rb) to `lib/rubocop/cop/custom/insecure_hash_algorithm.rb`.
2. Enable it in `.rubocop.yml`:

```yaml
require:
  - ./lib/rubocop/cop/custom/insecure_hash_algorithm

Custom/InsecureHashAlgorithm:
  Enabled: true
```

## Inspired by

- GitHub [`GitHub/InsecureHashAlgorithm`](https://github.com/github/rubocop-github/blob/c73612fa0d6b9ff0e07c209d8a957abe995ed285/lib/rubocop/cop/github/insecure_hash_algorithm.rb)
