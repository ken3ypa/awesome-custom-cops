# frozen_string_literal: true

require_relative "cop"

RSpec.describe RuboCop::Cop::Custom::ExampleRule, :config do
  it "registers an offense for `legacy_method`" do
    expect_offense(<<~RUBY)
      foo.legacy_method
          ^^^^^^^^^^^^^ Avoid `legacy_method`; use `preferred_method` instead.
    RUBY
  end

  it "does not register an offense for `preferred_method`" do
    expect_no_offenses(<<~RUBY)
      foo.preferred_method
    RUBY
  end
end
