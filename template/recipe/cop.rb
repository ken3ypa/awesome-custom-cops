# frozen_string_literal: true

module RuboCop
  module Cop
    module Custom
      # One-sentence summary of what this cop checks.
      #
      # @example
      #   # bad
      #   foo.legacy_method
      #
      #   # good
      #   foo.preferred_method
      class ExampleRule < Base
        MSG = "Avoid `legacy_method`; use `preferred_method` instead."
        RESTRICT_ON_SEND = %i[legacy_method].freeze

        def on_send(node)
          add_offense(node.loc.selector)
        end
        alias on_csend on_send
      end
    end
  end
end
