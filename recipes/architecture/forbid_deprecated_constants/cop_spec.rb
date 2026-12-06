# frozen_string_literal: true

require_relative "cop"

RSpec.describe RuboCop::Cop::Custom::ForbidDeprecatedConstants, :config do
  let(:cop_config) do
    {
      "DeprecatedConstants" => {
        "LegacyMailer" => "AccountMailer",
        "Billing::OldClient" => ""
      }
    }
  end

  it "registers an offense with a replacement hint for deprecated constants" do
    expect_offense(<<~RUBY)
      LegacyMailer.welcome(user).deliver_later
      ^^^^^^^^^^^^ `LegacyMailer` is deprecated; use `AccountMailer` instead.
    RUBY
  end

  it "registers an offense for root-qualified and namespaced deprecated constants" do
    expect_offense(<<~RUBY)
      ::Billing::OldClient.fetch(id)
      ^^^^^^^^^^^^^^^^^^^^ `Billing::OldClient` is deprecated and should not be referenced in new code.
    RUBY
  end

  it "does not register an offense for non-deprecated constants" do
    expect_no_offenses(<<~RUBY)
      AccountMailer.welcome(user).deliver_later
      Billing::Client.fetch(id)
    RUBY
  end
end
