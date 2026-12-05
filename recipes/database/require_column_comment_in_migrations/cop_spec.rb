# frozen_string_literal: true

require_relative "cop"

RSpec.describe RuboCop::Cop::Custom::RequireColumnCommentInMigrations, :config do
  it "registers an offense for `add_column` without `comment:`" do
    expect_offense(<<~RUBY)
      add_column :users, :role, :string, null: false
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Specify a `comment:` option when adding a database column.
    RUBY
  end

  it "registers an offense for table column definitions without `comment:`" do
    expect_offense(<<~RUBY)
      create_table :users do |t|
        t.string :email, null: false
        ^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Specify a `comment:` option when adding a database column.
        t.timestamps
      end
    RUBY
  end

  it "does not register an offense when `comment:` is provided" do
    expect_no_offenses(<<~RUBY)
      add_column :users, :role, :string, null: false, comment: "Authorization role"

      create_table :users do |t|
        t.string :email, null: false, comment: "Login email address"
        t.timestamps
      end
    RUBY
  end
end
