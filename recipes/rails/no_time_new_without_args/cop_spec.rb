# frozen_string_literal: true

require_relative "cop"

RSpec.describe RuboCop::Cop::Custom::NoTimeNewWithoutArgs, :config do
  it "registers an offense and autocorrects bare `Time.new`" do
    expect_offense(<<~RUBY)
      now = Time.new
            ^^^^^^^^ Use `Time.current` instead of `Time.new` without arguments.
    RUBY

    expect_correction(<<~RUBY)
      now = Time.current
    RUBY
  end

  it "registers an offense and autocorrects `::Time.new`" do
    expect_offense(<<~RUBY)
      now = ::Time.new
            ^^^^^^^^^^ Use `Time.current` instead of `Time.new` without arguments.
    RUBY

    expect_correction(<<~RUBY)
      now = Time.current
    RUBY
  end

  it "does not register an offense when `Time.new` is given arguments" do
    expect_no_offenses(<<~RUBY)
      Time.new(2026, 12, 6, 9, 0, 0, "+09:00")
    RUBY
  end
end
