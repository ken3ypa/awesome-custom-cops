# frozen_string_literal: true

require_relative "cop"

RSpec.describe RuboCop::Cop::Custom::AvoidConnectionExecuteForReads, :config do
  it "registers an offense for `connection.execute` with a SELECT query" do
    expect_offense(<<~RUBY)
      ActiveRecord::Base.connection.execute("SELECT * FROM reports")
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Avoid `connection.execute` for SELECT queries; use `select_all` or ActiveRecord queries so reads can hit replicas.
    RUBY
  end

  it "registers an offense for `connection.execute` with a CTE (`WITH`) query" do
    expect_offense(<<~RUBY)
      connection.execute("  WITH active AS (SELECT id FROM users) SELECT * FROM active")
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Avoid `connection.execute` for SELECT queries; use `select_all` or ActiveRecord queries so reads can hit replicas.
    RUBY
  end

  it "does not register an offense for `connection.select_all`" do
    expect_no_offenses(<<~RUBY)
      connection.select_all("SELECT * FROM reports")
    RUBY
  end

  it "does not register an offense for DDL or write queries via `connection.execute`" do
    expect_no_offenses(<<~RUBY)
      connection.execute("ANALYZE reports")
    RUBY
  end
end
