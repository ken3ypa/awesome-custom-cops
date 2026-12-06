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
        VISIBILITY_MODIFIERS = %i[public protected private].freeze

        def on_class(node)
          nodes = class_body_nodes(node)
          hidden = post_hoc_non_public_methods(nodes)

          public_method_defs(nodes).each do |method_node|
            next if ALLOWED_PUBLIC_METHODS.include?(method_node.method_name)
            next if hidden.include?(method_node.method_name)

            add_offense(method_node, message: format(MSG, method: method_node.method_name))
          end
        end

        private

        def class_body_nodes(node)
          body = node.body
          return [] unless body

          body.begin_type? ? body.children : [body]
        end

        def public_method_defs(nodes)
          visibility = :public
          nodes.each_with_object([]) do |child, result|
            if section_visibility_modifier?(child)
              visibility = child.method_name
            elsif visibility == :public && child.type?(:def, :defs)
              result << child
            end
          end
        end

        def section_visibility_modifier?(node)
          node.send_type? && node.receiver.nil? && node.arguments.empty? &&
            VISIBILITY_MODIFIERS.include?(node.method_name)
        end

        def post_hoc_non_public_methods(nodes)
          nodes.each_with_object([]) do |child, names|
            next unless child.send_type? && child.receiver.nil?
            next unless %i[private protected].include?(child.method_name)

            child.arguments.each do |arg|
              names << arg.value.to_sym if arg.type?(:sym, :str)
            end
          end
        end
      end
    end
  end
end
