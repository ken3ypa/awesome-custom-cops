# frozen_string_literal: true

module RuboCop
  module Cop
    module Custom
      # Forbids keyword arguments in Sidekiq worker `perform` methods.
      # Sidekiq serializes job arguments as JSON, converting symbol keys into
      # strings and breaking Ruby keyword arguments at execution time.
      #
      # @example
      #   # bad
      #   class SyncWorker
      #     include Sidekiq::Job
      #     def perform(user_id:, force: false); end
      #   end
      #
      #   # good
      #   class SyncWorker
      #     include Sidekiq::Job
      #     def perform(user_id, options = {}); end
      #   end
      class NoKeywordArgsInSidekiqWorker < Base
        MSG = "Do not use keyword arguments in Sidekiq worker `perform` methods; " \
              "JSON serialization turns keys into strings."

        def_node_search :includes_sidekiq?, <<~PATTERN
          (send nil? :include (const (const {nil? cbase} :Sidekiq) {:Job :Worker}))
        PATTERN

        def on_class(node)
          return unless includes_sidekiq?(node)

          node.each_descendant(:def) do |def_node|
            next unless def_node.method?(:perform)

            def_node.arguments.each do |arg|
              add_offense(arg) if arg.type?(:kwarg, :kwoptarg, :kwrestarg)
            end
          end
        end
      end
    end
  end
end
