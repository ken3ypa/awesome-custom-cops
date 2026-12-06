# frozen_string_literal: true

module RuboCop
  module Cop
    module Custom
      # Discourages `connection.execute` for read-only SELECT queries.
      # In primary/replica setups, `execute` routes to the primary node,
      # whereas `select_all` / `select_value` can use read replicas.
      #
      # @example
      #   # bad
      #   connection.execute("SELECT * FROM reports")
      #
      #   # good
      #   connection.select_all("SELECT * FROM reports")
      class AvoidConnectionExecuteForReads < Base
        MSG = "Avoid `connection.execute` for SELECT queries; " \
              "use `select_all` or ActiveRecord queries so reads can hit replicas."
        RESTRICT_ON_SEND = %i[execute].freeze
        SELECT_SQL = /\A\s*(?:SELECT|WITH)\b/i

        def_node_matcher :connection_execute_sql, <<~PATTERN
          (send (send _ :connection) :execute (str $_) ...)
        PATTERN

        def on_send(node)
          connection_execute_sql(node) do |sql|
            add_offense(node) if SELECT_SQL.match?(sql)
          end
        end
      end
    end
  end
end
