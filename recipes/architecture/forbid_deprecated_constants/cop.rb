# frozen_string_literal: true

module RuboCop
  module Cop
    module Custom
      # Flags references to deprecated constants slated for removal or
      # replacement. Configure `DeprecatedConstants` as a map of
      # `OldConst: ReplacementConst` in `.rubocop.yml`.
      #
      # @example
      #   # bad (when LegacyMailer is deprecated in favor of AccountMailer)
      #   LegacyMailer.welcome(user).deliver_later
      #
      #   # good
      #   AccountMailer.welcome(user).deliver_later
      class ForbidDeprecatedConstants < Base
        MSG_WITH_REPLACEMENT = "`%<old>s` is deprecated; use `%<replacement>s` instead."
        MSG_WITHOUT_REPLACEMENT = "`%<old>s` is deprecated and should not be referenced in new code."
        DEFAULT_DEPRECATED = { "LegacyMailer" => "AccountMailer" }.freeze

        def on_const(node)
          return if node.parent&.const_type?

          const_name = normalized_const_name(node)
          return unless deprecated_constants.key?(const_name)

          replacement = deprecated_constants[const_name]
          message = if replacement && !replacement.empty?
                      format(MSG_WITH_REPLACEMENT, old: const_name, replacement: replacement)
                    else
                      format(MSG_WITHOUT_REPLACEMENT, old: const_name)
                    end

          add_offense(node, message: message)
        end

        private

        def deprecated_constants
          cop_config["DeprecatedConstants"] || DEFAULT_DEPRECATED
        end

        def normalized_const_name(node)
          node.const_name.delete_prefix("::")
        end
      end
    end
  end
end
