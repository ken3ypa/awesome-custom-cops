# frozen_string_literal: true

require_relative "cop"

RSpec.describe RuboCop::Cop::Custom::ForbidBroadRescue, :config do
  it "registers an offense for bare `rescue` without re-raising" do
    expect_offense(<<~RUBY)
      begin
        fetch_invoice
      rescue
      ^^^^^^ Avoid broad `rescue` / `rescue StandardError` without re-raising; rescue specific exception classes.
        nil
      end
    RUBY
  end

  it "registers an offense for `rescue StandardError` without re-raising" do
    expect_offense(<<~RUBY)
      begin
        fetch_invoice
      rescue StandardError => e
      ^^^^^^ Avoid broad `rescue` / `rescue StandardError` without re-raising; rescue specific exception classes.
        Rails.logger.error(e.message)
        nil
      end
    RUBY
  end

  it "does not register an offense when rescuing specific exception classes" do
    expect_no_offenses(<<~RUBY)
      begin
        fetch_invoice
      rescue Net::ReadTimeout, Faraday::ConnectionFailed => e
        Rails.logger.error(e.message)
        nil
      end
    RUBY
  end

  it "does not register an offense when `rescue StandardError` re-raises" do
    expect_no_offenses(<<~RUBY)
      begin
        fetch_invoice
      rescue StandardError => e
        Rails.logger.error(e.message)
        raise
      end
    RUBY
  end
end
