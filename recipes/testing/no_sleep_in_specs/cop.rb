# frozen_string_literal: true

module RuboCop
  module Cop
    module Custom
      # Forbids `sleep` calls in specs, which slow down CI and introduce
      # timing-dependent flakiness. Prefer Capybara matchers, `travel_to`,
      # or explicit synchronization helpers.
      #
      # @example
      #   # bad
      #   sleep 2
      #   Kernel.sleep(0.5)
      #
      #   # good
      #   expect(page).to have_content("Saved")
      #   travel_to(2.seconds.from_now) { ... }
      class NoSleepInSpecs < Base
        MSG = "Avoid `sleep` in specs; use Capybara waiting matchers or time helpers (`travel_to` / `travel`) instead."
        RESTRICT_ON_SEND = %i[sleep].freeze

        def_node_matcher :sleep_call?, <<~PATTERN
          (send {nil? (const {nil? cbase} :Kernel)} :sleep ...)
        PATTERN

        def on_send(node)
          add_offense(node) if sleep_call?(node)
        end
      end
    end
  end
end
