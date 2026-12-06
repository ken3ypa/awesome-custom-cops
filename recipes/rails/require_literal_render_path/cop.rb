# frozen_string_literal: true

module RuboCop
  module Cop
    module Custom
      # Requires literal string or symbol template paths in Rails `render`
      # calls so views remain statically discoverable and greppable.
      #
      # @example
      #   # bad
      #   render "widgets/#{kind}"
      #   render partial: partial_name
      #
      #   # good
      #   render "widgets/chart"
      #   render partial: "widgets/chart"
      class RequireLiteralRenderPath < Base
        MSG = "Use a literal string or symbol for the `render` template/partial path so template usages stay greppable."
        RESTRICT_ON_SEND = %i[render render_to_string].freeze
        PATH_KEYS = %i[partial template action].freeze

        def on_send(node)
          return if node.receiver

          first_arg = node.first_argument
          return unless first_arg

          if first_arg.hash_type?
            check_hash_arg(first_arg)
          elsif !first_arg.type?(:str, :sym)
            add_offense(first_arg)
          end
        end

        private

        def check_hash_arg(hash_node)
          hash_node.each_pair do |key, value|
            next unless key.sym_type? && PATH_KEYS.include?(key.value)

            add_offense(value) unless value.type?(:str, :sym)
          end
        end
      end
    end
  end
end
