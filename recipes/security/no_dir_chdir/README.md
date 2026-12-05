# Forbid `Dir.chdir` in Multi-Threaded Apps

## Why

`Dir.chdir` changes the current working directory for the entire OS process, not just the current thread. Under Puma, Sidekiq, or any multi-threaded runtime, concurrent requests can silently read or write files in the wrong directory (and Ruby emits a conflicting-chdir warning).

Pass `chdir:` directly to `Open3.capture3` / `Process.spawn` / `system`, or use absolute `Pathname` objects instead.

## Examples

```ruby
# bad
Dir.chdir(tmp_path) { system("convert", "in.png", "out.png") }

# good
Open3.capture3("convert", "in.png", "out.png", chdir: tmp_path)
```

## Setup

1. Copy [`cop.rb`](cop.rb) to `lib/rubocop/cop/custom/no_dir_chdir.rb`.
2. Enable it in `.rubocop.yml`:

```yaml
require:
  - ./lib/rubocop/cop/custom/no_dir_chdir

Custom/NoDirChdir:
  Enabled: true
  Exclude:
    - Rakefile
    - lib/tasks/**/*
```

## Inspired by

- Discourse [`Discourse/NoChdir`](https://github.com/discourse/rubocop-discourse/blob/cf2d4fbb473b0f23bb805c851a1868d53957488d/lib/rubocop/cop/discourse/no_chdir.rb)
