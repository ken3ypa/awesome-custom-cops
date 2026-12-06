# frozen_string_literal: true

module RuboCop
  module Cop
    module Custom
      # Blocks new classes from inheriting from deprecated base classes during
      # an incremental migration. Configure `ForbiddenSuperclasses` in
      # `.rubocop.yml` and freeze existing subclasses via `Exclude:`.
      #
      # @example
      #   # bad (when LegacyBaseController is listed in ForbiddenSuperclasses)
      #   class ReportsController < LegacyBaseController
      #   end
      #
      #   # good
      #   class ReportsController < ApplicationController
      #   end
      class ForbidLegacySuperclass < Base
        MSG = "Do not inherit from deprecated `%<superclass>s`; use the replacement base class instead."
        DEFAULT_FORBIDDEN = %w[LegacyBaseController].freeze

        def on_class(node)
          parent = node.parent_class
          return unless parent&.const_type?

          superclass_name = parent.const_name
          return unless forbidden_superclasses.include?(superclass_name)

          add_offense(parent, message: format(MSG, superclass: superclass_name))
        end

        private

        def forbidden_superclasses
          Array(cop_config["ForbiddenSuperclasses"] || DEFAULT_FORBIDDEN)
        end
      end
    end
  end
end
