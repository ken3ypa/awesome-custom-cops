# Forbid `sleep` in Specs

## Why

Hardcoded `sleep` calls in system or unit specs inflate CI runtime and still flake when CI runners are under heavy load. Replacing `sleep` with Capybara's built-in retry matchers (`have_content`, `have_selector`) or ActiveSupport's `travel` / `travel_to` makes test suites both faster and deterministic.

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
