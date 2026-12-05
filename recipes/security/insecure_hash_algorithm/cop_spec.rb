# frozen_string_literal: true

require_relative "cop"

RSpec.describe RuboCop::Cop::Custom::InsecureHashAlgorithm, :config do
  it "registers an offense for `Digest::MD5` and `Digest::SHA1`" do
    expect_offense(<<~RUBY)
      Digest::MD5.hexdigest(payload)
      ^^^^^^^^^^^ Avoid insecure hash algorithm (MD5/SHA-1); prefer SHA-256 or stronger.
      ::Digest::SHA1.hexdigest(payload)
      ^^^^^^^^^^^^^^ Avoid insecure hash algorithm (MD5/SHA-1); prefer SHA-256 or stronger.
    RUBY
  end

  it "registers an offense for `OpenSSL::Digest` with MD5 or SHA1" do
    expect_offense(<<~RUBY)
      OpenSSL::Digest::SHA1.hexdigest(payload)
      ^^^^^^^^^^^^^^^^^^^^^ Avoid insecure hash algorithm (MD5/SHA-1); prefer SHA-256 or stronger.
      OpenSSL::Digest.new("md5")
      ^^^^^^^^^^^^^^^^^^^^^^^^^^ Avoid insecure hash algorithm (MD5/SHA-1); prefer SHA-256 or stronger.
    RUBY
  end

  it "does not register an offense for SHA-256" do
    expect_no_offenses(<<~RUBY)
      Digest::SHA256.hexdigest(payload)
      OpenSSL::Digest.new("SHA256")
    RUBY
  end
end
