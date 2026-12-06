---
name: author-custom-cop
description: >-
  Design, implement, and test a new RuboCop custom cop from a team convention,
  code review comment, or incident postmortem. Use when the user wants to write
  a custom RuboCop cop (RuboCop::Cop::Base) with NodePattern matchers, optional
  AutoCorrector, and ExpectOffense RSpec tests.
---

# Author Custom Cop

Turn a recurring code review comment, production incident, or architecture rule into a minimal, fast, tested RuboCop custom cop.

## Step 1: Clarify the rule contract

Before writing code, define four items:

1. Exact `# bad` patterns, including variants like `::Const` and safe navigation (`&.`).
2. Exact `# good` patterns, including legitimate edge cases that must not trigger false positives.
3. Scope (`Include:` / `Exclude:` globs in `.rubocop.yml`, such as `db/migrate/**/*.rb`, `app/services/**/*.rb`, `spec/**/*_spec.rb`).
4. AutoCorrectability: add `extend AutoCorrector` only when the replacement is semantically equivalent and safe. Otherwise omit autocorrect and make `MSG` actionable.

## Step 2: Implement the cop (`RuboCop::Cop::Base`)

Follow these rules and watch for common pitfalls:

- Subclass `RuboCop::Cop::Base`, never the legacy `RuboCop::Cop::Cop`.
- Set `RESTRICT_ON_SEND` whenever implementing `on_send` so RuboCop skips unrelated send nodes.
- Alias `on_csend` to `on_send` (`alias on_csend on_send`) if the method can be called with `&.`.
- In `def_node_matcher`, `%CONST` compares against the constant as a single value (`==`), not array membership. To match one of several symbols, write `{:foo :bar :baz}` in the pattern.
- Match both unqualified and root-qualified constants with `(const {nil? cbase} :Foo)` so both `Dir.chdir` and `::Dir.chdir` are caught.
- On `RuboCop::AST::HashNode`, `hash_node.each_pair` yields `|key, value|` (2 args), while `hash_node.pairs.each` yields `|pair|` (1 arg).
- Keep `MSG` short and direct: name what to avoid and what to use instead in one sentence.

### Minimal template

```ruby
# frozen_string_literal: true

module RuboCop
  module Cop
    module Custom
      # Brief explanation of what this cop catches.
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

## Step 3: Write focused RSpec tests (`ExpectOffense`)

Cover at minimum:

1. Primary `# bad` patterns with exact `^^^^` offense range and message.
2. Variants such as safe navigation (`&.`), root constants (`::Foo`), and extra keyword options.
3. Similar `# good` patterns to confirm zero false positives.
4. `expect_correction` if `extend AutoCorrector` is included.

## Step 4: Wire up and verify

1. Require the cop in `.rubocop.yml` and set `Include:` / `Exclude:`.
2. Run the cop's spec (`bundle exec rspec <spec_path>`).
3. Run `bundle exec rubocop --only <Department>/<CopName>` across the codebase to check real matches and false positives.
4. On a legacy codebase with existing offenses, freeze existing files in `.rubocop_todo.yml` or `Exclude:` so new code is checked immediately.
