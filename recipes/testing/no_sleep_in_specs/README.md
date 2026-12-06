# Forbid `sleep` in Specs

## Why

Hardcoded `sleep` calls slow down CI and still flake when runners are busy. Use Capybara's waiting matchers (`have_content`, `have_selector`) or ActiveSupport's `travel` / `travel_to` instead.

## Examples

```ruby
# bad
click_button "Save"
sleep 2
expect(page).to have_text("Saved")

# good
click_button "Save"
expect(page).to have_text("Saved", wait: 5)
```

## Setup

1. Copy [`cop.rb`](cop.rb) to `lib/rubocop/cop/custom/no_sleep_in_specs.rb`.
2. Scope it to test files in `.rubocop.yml`:

```yaml
require:
  - ./lib/rubocop/cop/custom/no_sleep_in_specs

Custom/NoSleepInSpecs:
  Enabled: true
  Include:
    - spec/**/*_spec.rb
    - test/**/*_test.rb
```

## Customization ideas

- Customize `MSG` to point developers to your project's own async-wait helper or `ActiveSupport::Testing::TimeHelpers`.
