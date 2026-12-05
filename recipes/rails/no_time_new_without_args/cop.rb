# frozen_string_literal: true

module RuboCop
  module Cop
    module Custom
      # Flags `Time.new` called without arguments (which uses the OS local
      # timezone instead of `Time.zone`) and autocorrects it to `Time.current`.
      #
      # @example
      #   # bad
      #   now = Time.new
      #
      #   # good
      #   now = Time.current
      #   birthday = Time.new(2026, 1, 1)
      class NoTimeNewWithoutArgs < Base
        extend AutoCorrector

        MSG = "Use `Time.current` instead of `Time.new` without arguments."
        RESTRICT_ON_SEND = %i[new].freeze

        def_node_matcher :time_new_without_args?, <<~PATTERN
          (send (const {nil? cbase} :Time) :new)
        PATTERN

        def on_send(node)
          return unless time_new_without_args?(node)

          add_offense(node) do |corrector|
            corrector.replace(node, "Time.current")
          end
        end
      end
    end
  end
end
