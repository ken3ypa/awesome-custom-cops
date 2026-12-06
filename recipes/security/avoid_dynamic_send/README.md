# Avoid Dynamic `send` / `public_send`

## Why

Calling `send` or `public_send` with a runtime variable or interpolated string breaks grepability, hides call graphs from static tools, and can introduce remote code execution bugs if untrusted input reaches the method name.

Allowing literal symbols and strings while flagging dynamic arguments pushes callers toward an explicit `case` statement.

## Examples

```ruby
# bad
exporter.public_send(format_name)

# good
case format_name
when "csv" then exporter.csv
when "json" then exporter.json
end
```

## Setup

1. Copy [`cop.rb`](cop.rb) to `lib/rubocop/cop/custom/avoid_dynamic_send.rb`.
2. Enable it in `.rubocop.yml`:

```yaml
require:
  - ./lib/rubocop/cop/custom/avoid_dynamic_send

Custom/AvoidDynamicSend:
  Enabled: true
  Exclude:
    - spec/**/*
```

## Inspired by

- GitHub [`GitHub/AvoidObjectSendWithDynamicMethod`](https://github.com/github/rubocop-github/blob/c73612fa0d6b9ff0e07c209d8a957abe995ed285/lib/rubocop/cop/github/avoid_object_send_with_dynamic_method.rb)
