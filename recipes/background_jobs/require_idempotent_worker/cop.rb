# frozen_string_literal: true

module RuboCop
  module Cop
    module Custom
      # Requires Sidekiq worker classes to explicitly declare `idempotent!`.
      # Making idempotency opt-out (via `# rubocop:disable` with a reason)
      # encourages safe retries and job deduplication by default.
      #
      # @example
      #   # bad
      #   class SyncWorker
      #     include Sidekiq::Job
      #     def perform(id); end
      #   end
      #
      #   # good
      #   class SyncWorker
      #     include Sidekiq::Job
      #     idempotent!
      #     def perform(id); end
      #   end
      class RequireIdempotentWorker < Base
        MSG = "Declare `idempotent!` on Sidekiq workers, " \
              "or disable this cop with a comment explaining why retries are unsafe."

        def_node_search :includes_sidekiq?, <<~PATTERN
          (send nil? :include (const (const {nil? cbase} :Sidekiq) {:Job :Worker}))
        PATTERN

        def_node_search :declares_idempotent?, <<~PATTERN
          (send nil? :idempotent! ...)
        PATTERN

        def on_class(node)
          return unless includes_sidekiq?(node)
          return if declares_idempotent?(node)

          add_offense(node.loc.name)
        end
      end
    end
  end
end
