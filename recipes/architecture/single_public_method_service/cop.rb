# frozen_string_literal: true

module RuboCop
  module Cop
    module Custom
      # Enforces that Service classes expose only a single public entrypoint
      # (`call` and/or `self.call`), keeping helper methods `private` so
      # services stay focused instead of turning into grab-bag utility classes.
      #
      # @example
      #   # bad
      #   class PublishInvoiceService
      #     def call; end
      #     def send_email; end
      #   end
      #
      #   # good
      #   class PublishInvoiceService
      #     def initialize(invoice); @invoice = invoice; end
      #     def call; send_email; end
      #
      #     private
      #
      #     def send_email; end
      #   end
      class SinglePublicMethodService < Base
        MSG = "Service classes should only expose `call` (and `initialize`) publicly; make `%<method>s` private."
        ALLOWED_PUBLIC_METHODS = %i[initialize call].freeze

        def on_class(node)
          body = node.body
          return unless body

          nodes = body.begin_type? ? body.children : [body]
          visibility = :public

          nodes.each do |child|
            if visibility_modifier?(child)
              visibility = child.method_name
              next
            end

            next unless visibility == :public
            next unless child.type?(:def, :defs)
            next if ALLOWED_PUBLIC_METHODS.include?(child.method_name)

            add_offense(child, message: format(MSG, method: child.method_name))
          end
        end

        private

        def visibility_modifier?(node)
          node.send_type? && node.receiver.nil? && node.arguments.empty? &&
            %i[public protected private].include?(node.method_name)
        end
      end
    end
  end
end
