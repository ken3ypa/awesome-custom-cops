# frozen_string_literal: true

require_relative "cop"

RSpec.describe RuboCop::Cop::Custom::NoTlsVerificationBypass, :config do
  it "registers an offense for `OpenSSL::SSL::VERIFY_NONE`" do
    expect_offense(<<~RUBY)
      http.verify_mode = OpenSSL::SSL::VERIFY_NONE
                         ^^^^^^^^^^^^^^^^^^^^^^^^^ Do not disable TLS certificate or hostname verification.
    RUBY
  end

  it "registers an offense for `::OpenSSL::SSL::VERIFY_NONE`" do
    expect_offense(<<~RUBY)
      ctx.verify_mode = ::OpenSSL::SSL::VERIFY_NONE
                        ^^^^^^^^^^^^^^^^^^^^^^^^^^^ Do not disable TLS certificate or hostname verification.
    RUBY
  end

  it "registers an offense for TLS-disabling hash options" do
    expect_offense(<<~RUBY)
      Faraday.new(url, ssl: { verify: false, verify_hostname: false })
                              ^^^^^^^^^^^^^ Do not disable TLS certificate or hostname verification.
                                             ^^^^^^^^^^^^^^^^^^^^^^ Do not disable TLS certificate or hostname verification.
    RUBY
  end

  it "does not register an offense when verification remains enabled" do
    expect_no_offenses(<<~RUBY)
      http.verify_mode = OpenSSL::SSL::VERIFY_PEER
      Faraday.new(url, ssl: { verify: true })
    RUBY
  end
end
