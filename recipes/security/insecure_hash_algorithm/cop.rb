# frozen_string_literal: true

module RuboCop
  module Cop
    module Custom
      # Flags weak cryptographic hash algorithms (MD5 and SHA-1) via `Digest`
      # or `OpenSSL::Digest`.
      #
      # @example
      #   # bad
      #   Digest::MD5.hexdigest(token)
      #   OpenSSL::Digest.new("SHA1")
      #
      #   # good
      #   Digest::SHA256.hexdigest(token)
      class InsecureHashAlgorithm < Base
        MSG = "Avoid insecure hash algorithm (MD5/SHA-1); prefer SHA-256 or stronger."
        WEAK_ALGORITHMS = /\A(?:md5|sha-?1)\z/i

        def_node_matcher :weak_digest_const?, <<~PATTERN
          {
            (const (const {nil? cbase} :Digest) {:MD5 :SHA1})
            (const (const (const {nil? cbase} :OpenSSL) :Digest) {:MD5 :SHA1})
          }
        PATTERN

        def_node_matcher :weak_openssl_digest_new?, <<~PATTERN
          (send (const (const {nil? cbase} :OpenSSL) :Digest) {:new :digest :hexdigest} (str #weak_algorithm?) ...)
        PATTERN

        def on_const(node)
          add_offense(node) if weak_digest_const?(node)
        end

        def on_send(node)
          add_offense(node) if weak_openssl_digest_new?(node)
        end

        private

        def weak_algorithm?(name)
          WEAK_ALGORITHMS.match?(name)
        end
      end
    end
  end
end
