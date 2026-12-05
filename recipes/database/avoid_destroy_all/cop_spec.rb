# frozen_string_literal: true

require_relative "cop"

RSpec.describe RuboCop::Cop::Custom::AvoidDestroyAll, :config do
  it "registers an offense when calling `destroy_all` on a relation" do
    expect_offense(<<~RUBY)
      Session.where(expired: true).destroy_all
                                   ^^^^^^^^^^^ Avoid `destroy_all`; prefer `delete_all` or batched deletion unless callbacks are required.
    RUBY
  end

  it "registers an offense when calling `destroy_all` with safe navigation" do
    expect_offense(<<~RUBY)
      user&.sessions&.destroy_all
                      ^^^^^^^^^^^ Avoid `destroy_all`; prefer `delete_all` or batched deletion unless callbacks are required.
    RUBY
  end

  it "does not register an offense when calling `delete_all`" do
    expect_no_offenses(<<~RUBY)
      Session.where(expired: true).delete_all
    RUBY
  end

  it "does not register an offense for bare `destroy_all` without a receiver" do
    expect_no_offenses(<<~RUBY)
      destroy_all
    RUBY
  end
end
