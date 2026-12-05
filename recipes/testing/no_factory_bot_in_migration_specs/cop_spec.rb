# frozen_string_literal: true

require_relative "cop"

RSpec.describe RuboCop::Cop::Custom::NoFactoryBotInMigrationSpecs, :config do
  it "registers an offense for bare FactoryBot methods" do
    expect_offense(<<~RUBY)
      user = create(:user)
             ^^^^^^^^^^^^^ Avoid FactoryBot in migration specs; insert test rows directly via table helpers.
      list = build_list(:order, 2)
             ^^^^^^^^^^^^^^^^^^^^^ Avoid FactoryBot in migration specs; insert test rows directly via table helpers.
    RUBY
  end

  it "registers an offense for explicit `FactoryBot` receiver calls" do
    expect_offense(<<~RUBY)
      FactoryBot.create(:user)
      ^^^^^^^^^^^^^^^^^^^^^^^^ Avoid FactoryBot in migration specs; insert test rows directly via table helpers.
    RUBY
  end

  it "does not register an offense when creating rows via a table helper" do
    expect_no_offenses(<<~RUBY)
      users = table(:users)
      users.create!(email: "a@example.com")
    RUBY
  end
end
