# frozen_string_literal: true

module RuboCop
  module Cop
    module Custom
      # Discourages `dependent: :destroy` on ActiveRecord associations in favor
      # of database foreign keys (`ON DELETE CASCADE`) or explicit async cleanup.
      #
      # @example
      #   # bad
      #   has_many :comments, dependent: :destroy
      #
      #   # good
      #   has_many :comments
      #   has_many :comments, dependent: :delete_all
      class AvoidDependentDestroy < Base
        MSG = "Avoid `dependent: :destroy`; prefer a database foreign key constraint or explicit async cleanup."
        RESTRICT_ON_SEND = %i[has_many has_one belongs_to].freeze

        def_node_matcher :dependent_destroy_pair, <<~PATTERN
          (send nil? {:has_many :has_one :belongs_to} _ ...
            (hash <$(pair (sym :dependent) (sym :destroy)) ...>))
        PATTERN

        def on_send(node)
          dependent_destroy_pair(node) do |pair|
            add_offense(pair)
          end
        end
      end
    end
  end
end
