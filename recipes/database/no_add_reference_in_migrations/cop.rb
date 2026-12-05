# frozen_string_literal: true

module RuboCop
  module Cop
    module Custom
      # Discourages `add_reference`, `add_belongs_to`, `t.references`, and
      # `t.belongs_to` in migrations because they implicitly create
      # non-concurrent indexes by default, locking large tables.
      #
      # @example
      #   # bad
      #   add_reference :posts, :author
      #   t.references :author
      #
      #   # good
      #   add_column :posts, :author_id, :bigint
      #   add_index :posts, :author_id, algorithm: :concurrently
      class NoAddReferenceInMigrations < Base
        MSG = "Avoid `%<method>s` in migrations; add the column and a concurrent index explicitly."
        RESTRICT_ON_SEND = %i[add_reference add_belongs_to references belongs_to].freeze

        def_node_matcher :reference_helper?, <<~PATTERN
          {
            (send nil? {:add_reference :add_belongs_to} ...)
            (send !nil? {:references :belongs_to} ...)
          }
        PATTERN

        def on_send(node)
          return unless reference_helper?(node)

          add_offense(node, message: format(MSG, method: node.method_name))
        end
      end
    end
  end
end
