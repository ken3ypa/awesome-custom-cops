# frozen_string_literal: true

module RuboCop
  module Cop
    module Custom
      # Forbids FactoryBot helpers inside migration specs.
      # Factories depend on current model code and validations, causing old
      # migration specs to break when models evolve.
      #
      # @example
      #   # bad (in spec/migrations/)
      #   user = create(:user)
      #   FactoryBot.create(:order)
      #
      #   # good
      #   table(:users).create!(email: "a@example.com")
      class NoFactoryBotInMigrationSpecs < Base
        MSG = "Avoid FactoryBot in migration specs; insert test rows directly via table helpers."
        FACTORY_METHODS = %i[
          build
          build_list
          build_pair
          build_stubbed
          build_stubbed_list
          create
          create_list
          create_pair
          attributes_for
        ].freeze
        RESTRICT_ON_SEND = FACTORY_METHODS

        def_node_matcher :factory_bot_call?, <<~PATTERN
          (send {(const {nil? cbase} :FactoryBot) nil?}
            {:build :build_list :build_pair :build_stubbed :build_stubbed_list
             :create :create_list :create_pair :attributes_for} ...)
        PATTERN

        def on_send(node)
          add_offense(node) if factory_bot_call?(node)
        end
      end
    end
  end
end
