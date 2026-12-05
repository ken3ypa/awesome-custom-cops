---
name: author-custom-cop
description: >-
  Design, implement, and test a new RuboCop custom cop from a team convention,
  code review comment, or incident postmortem. Use when the user wants to write
  a custom RuboCop cop (RuboCop::Cop::Base) with NodePattern matchers, optional
  AutoCorrector, and ExpectOffense RSpec tests.
---

# Author Custom Cop

Turn a recurring code review comment, production incident, or architectural boundary into a minimal, fast, well-tested RuboCop custom cop.

## Step 1: Clarify the Rule Contract

Before writing code, define these four items explicitly:

1. **Exact `# bad` patterns** (including variants like `::Const`, safe navigation `&.`).
2. **Exact `# good` patterns** (including legitimate edge cases that must *not* trigger false positives).
3. **Scope** (`Include:` / `Exclude:` globs in `.rubocop.yml`, e.g., `db/migrate/**/*.rb`, `app/services/**/*.rb`, `spec/**/*_spec.rb`).
4. **AutoCorrectability**: Only add `extend AutoCorrector` when the replacement is 100% semantically equivalent and safe. Otherwise omit autocorrect and make `MSG` actionable.

---

## Step 2: Implement the Cop (`RuboCop::Cop::Base`)

Follow these RuboCop best practices and avoid common pitfalls:

- **Subclass `RuboCop::Cop::Base`** (never the legacy `RuboCop::Cop::Cop`).
- **Set `RESTRICT_ON_SEND`** whenever implementing `on_send` so RuboCop skips irrelevant send nodes (huge speed win on large repos).
- **Alias `on_csend` to `on_send`** (`alias on_csend on_send`) if the method can be invoked with safe navigation (`&.`).
- **Watch out for `def_node_matcher` pitfalls**:
  - `%CONST` compares against the constant as a single value (`==`), **not** array membership. To match one of several symbols, write `{:foo :bar :baz}` directly in the pattern.
  - Match both unqualified and root-qualified constants with `(const {nil? cbase} :Foo)` so both `Dir.chdir` and `::Dir.chdir` are caught.
- **Watch out for `RuboCop::AST::HashNode` pitfalls**:
  - `hash_node.each_pair` yields `|key, value|` (2 args), whereas `hash_node.pairs.each` yields `|pair|` (1 arg).
- **Keep `MSG` concise and prescriptive**: state what to avoid and what to use instead in one sentence.

### Minimal template

```ruby
# frozen_string_literal: true

module RuboCop
  module Cop
    module Custom
      # Brief explanation of what this cop prevents.
      #
      # @example
      #   # bad
      #   ...
      #
      #   # good
      #   ...
      class ExampleRule < Base
        MSG = "Avoid `foo`; use `bar` instead."
        RESTRICT_ON_SEND = %i[foo].freeze

        def_node_matcher :bad_foo?, <<~PATTERN
          (send _ :foo ...)
        PATTERN

        def on_send(node)
          add_offense(node) if bad_foo?(node)
        end
        alias on_csend on_send
      end
    end
  end
end
```

---

## Step 3: Write Focused RSpec Tests (`ExpectOffense`)

Test at minimum:
1. Primary `# bad` pattern(s) with exact `^^^^` offense range and message.
2. Edge-case variants (safe navigation `&. `, root constant `::Foo`, extra options/arguments).
3. Non-offense `# good` patterns that look similar to ensure zero false positives.
4. `expect_correction` if `extend AutoCorrector` is included.

---

## Step 4: Wire Up and Verify

1. Require the cop in `.rubocop.yml` and configure `Include:` / `Exclude:`.
2. Run the cop's spec (`bundle exec rspec <spec_path>`).
3. Run `bundle exec rubocop --only <Department>/<CopName>` across the codebase to confirm real-world signal and zero unexpected false positives.
4. If rolling out to a legacy codebase with existing offenses, freeze existing files in `.rubocop_todo.yml` or `Exclude:` rather than delaying enforcement on new code.
