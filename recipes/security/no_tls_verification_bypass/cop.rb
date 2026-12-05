# frozen_string_literal: true

module RuboCop
  module Cop
    module Custom
      # Flags attempts to disable TLS certificate or hostname verification,
      # such as `OpenSSL::SSL::VERIFY_NONE` or `verify_peer: false`.
      #
      # @example
      #   # bad
      #   http.verify_mode = OpenSSL::SSL::VERIFY_NONE
      #   Faraday.new(url, ssl: { verify: false })
      #
      #   # good
      #   http.verify_mode = OpenSSL::SSL::VERIFY_PEER
      class NoTlsVerificationBypass < Base
        MSG = "Do not disable TLS certificate or hostname verification."

        def_node_matcher :verify_none_const?, <<~PATTERN
          (const (const (const {nil? cbase} :OpenSSL) :SSL) :VERIFY_NONE)
        PATTERN

        def_node_matcher :disabled_tls_option?, <<~PATTERN
          (pair (sym {:verify :verify_peer :ssl_verify_peer :verify_hostname}) false)
        PATTERN

        def on_const(node)
          add_offense(node) if verify_none_const?(node)
        end

        def on_pair(node)
          add_offense(node) if disabled_tls_option?(node)
        end
      end
    end
  end
end
