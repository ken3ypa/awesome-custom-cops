# frozen_string_literal: true

module RuboCop
  module Cop
    module Custom
      # Discourages `destroy_all`, which loads every record into memory and
      # fires individual DELETE queries and callbacks.
      #
      # @example
      #   # bad
      #   Session.where("expires_at < ?", Time.current).destroy_all
      #
      #   # good
      #   Session.where("expires_at < ?", Time.current).delete_all
      class AvoidDestroyAll < Base
        MSG = "Avoid `destroy_all`; prefer `delete_all` or batched deletion unless callbacks are required."
        RESTRICT_ON_SEND = %i[destroy_all].freeze

        def on_send(node)
          return unless node.receiver

          add_offense(node.loc.selector)
        end
        alias on_csend on_send
      end
    end
  end
end
