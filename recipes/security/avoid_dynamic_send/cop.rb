# frozen_string_literal: true

module RuboCop
  module Cop
    module Custom
      # Discourages `send`, `public_send`, and `__send__` when the method name
      # is computed dynamically at runtime instead of being a literal symbol or
      # string. Prefer explicit `case` dispatch for clarity and safety.
      #
      # @example
      #   # bad
      #   exporter.public_send(format_name)
      #
      #   # good
      #   exporter.public_send(:csv)
      #   case format_name
      #   when "csv" then exporter.csv
      #   when "json" then exporter.json
      #   end
      class AvoidDynamicSend < Base
        MSG = "Avoid calling `%<method>s` with a dynamic method name; " \
              "use a literal symbol/string or explicit `case` dispatch."
        RESTRICT_ON_SEND = %i[send public_send __send__].freeze

        def on_send(node)
          first_arg = node.first_argument
          return if first_arg.nil? || first_arg.type?(:sym, :str)

          add_offense(node, message: format(MSG, method: node.method_name))
        end
        alias on_csend on_send
      end
    end
  end
end
