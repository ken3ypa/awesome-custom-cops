# frozen_string_literal: true

module RuboCop
  module Cop
    module Custom
      # Requires a `comment:` option when adding columns in ActiveRecord
      # migrations (`add_column` and column definitions inside `create_table`
      # or `change_table`), keeping database schemas self-documenting.
      #
      # @example
      #   # bad
      #   add_column :users, :role, :string
      #   create_table :users do |t|
      #     t.string :email, null: false
      #   end
      #
      #   # good
      #   add_column :users, :role, :string, comment: "Authorization role"
      #   create_table :users do |t|
      #     t.string :email, null: false, comment: "Login email address"
      #     t.timestamps
      #   end
      class RequireColumnCommentInMigrations < Base
        MSG = "Specify a `comment:` option when adding a database column."
        COLUMN_METHODS = %i[
          bigint binary boolean date datetime decimal float integer
          json jsonb string text time timestamp uuid
        ].freeze
        RESTRICT_ON_SEND = (%i[add_column] + COLUMN_METHODS).freeze

        def_node_matcher :has_comment_option?, <<~PATTERN
          (send _ _ ... (hash <(pair (sym :comment) _) ...>))
        PATTERN

        def_node_matcher :table_column_call?, <<~PATTERN
          (send !nil? {:bigint :binary :boolean :date :datetime :decimal :float :integer
                       :json :jsonb :string :text :time :timestamp :uuid} _ ...)
        PATTERN

        def on_send(node)
          return unless target_column_definition?(node)
          return if has_comment_option?(node)

          add_offense(node)
        end

        private

        def target_column_definition?(node)
          (node.receiver.nil? && node.method?(:add_column)) || table_column_call?(node)
        end
      end
    end
  end
end
