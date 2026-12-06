# frozen_string_literal: true

module RuboCop
  module Cop
    module Custom
      # Flags broad `rescue` / `rescue StandardError` handlers that do not
      # re-raise. Unlike `Lint/SuppressedException` (which only catches empty
      # rescue bodies), this catches handlers that log or return a fallback
      # value while hiding unexpected programming errors (`NoMethodError`,
      # `TypeError`, etc.).
      #
      # @example
      #   # bad
      #   begin
      #     fetch_invoice
      #   rescue StandardError => e
      #     Rails.logger.error(e)
      #     nil
      #   end
      #
      #   # good
      #   begin
      #     fetch_invoice
      #   rescue Net::ReadTimeout => e
      #     Rails.logger.error(e)
      #     nil
      #   end
      #
      #   # good (re-raises after logging or cleanup)
      #   begin
      #     fetch_invoice
      #   rescue StandardError => e
      #     Rails.logger.error(e)
      #     raise
      #   end
      class ForbidBroadRescue < Base
        MSG = "Avoid broad `rescue` / `rescue StandardError` without re-raising; rescue specific exception classes."

        def_node_matcher :standard_error_const?, <<~PATTERN
          (const {nil? cbase} :StandardError)
        PATTERN

        def_node_search :raises?, <<~PATTERN
          (send nil? {:raise :fail} ...)
        PATTERN

        def on_resbody(node)
          return unless broad_rescue?(node)
          return if node.body && raises?(node.body)

          add_offense(node.loc.keyword)
        end

        private

        def broad_rescue?(node)
          exceptions = node.exceptions
          return true if exceptions.empty?

          exceptions.any? { |exc| standard_error_const?(exc) }
        end
      end
    end
  end
end
