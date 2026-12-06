# frozen_string_literal: true

module RuboCop
  module Cop
    module Custom
      # Forbids `Dir.chdir`, which mutates process-wide working directory state
      # and causes race conditions in multi-threaded servers (Puma / Sidekiq).
      #
      # @example
      #   # bad
      #   Dir.chdir(tmp_dir) { system("ls") }
      #
      #   # good
      #   Open3.capture3("ls", chdir: tmp_dir)
      class NoDirChdir < Base
        MSG = "Avoid `Dir.chdir`; it mutates process-global state and is not thread-safe. " \
              "Pass `chdir:` to `Open3` or `system` instead."
        RESTRICT_ON_SEND = %i[chdir].freeze

        def_node_matcher :dir_chdir?, <<~PATTERN
          (send (const {nil? cbase} :Dir) :chdir ...)
        PATTERN

        def on_send(node)
          add_offense(node) if dir_chdir?(node)
        end
      end
    end
  end
end
