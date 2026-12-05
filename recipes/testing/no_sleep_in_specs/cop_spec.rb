# frozen_string_literal: true

require_relative "cop"

RSpec.describe RuboCop::Cop::Custom::NoSleepInSpecs, :config do
  it "registers an offense for bare `sleep` calls" do
    expect_offense(<<~RUBY)
      sleep 1
      ^^^^^^^ Avoid `sleep` in specs; use Capybara waiting matchers or time helpers (`travel_to` / `travel`) instead.
    RUBY
  end

  it "registers an offense for `Kernel.sleep`" do
    expect_offense(<<~RUBY)
      Kernel.sleep(0.5)
      ^^^^^^^^^^^^^^^^^ Avoid `sleep` in specs; use Capybara waiting matchers or time helpers (`travel_to` / `travel`) instead.
    RUBY
  end

  it "does not register an offense for domain methods named `sleep` on another object" do
    expect_no_offenses(<<~RUBY)
      pet.sleep
    RUBY
  end
end
