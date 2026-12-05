# frozen_string_literal: true

require_relative "cop"

RSpec.describe RuboCop::Cop::Custom::NoAddReferenceInMigrations, :config do
  it "registers an offense for `add_reference` and `add_belongs_to`" do
    expect_offense(<<~RUBY)
      class AddAuthorToPosts < ActiveRecord::Migration[7.1]
        def change
          add_reference :posts, :author
          ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Avoid `add_reference` in migrations; add the column and a concurrent index explicitly.
          add_belongs_to :posts, :category
          ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Avoid `add_belongs_to` in migrations; add the column and a concurrent index explicitly.
        end
      end
    RUBY
  end

  it "registers an offense for `t.references` and `t.belongs_to`" do
    expect_offense(<<~RUBY)
      change_table :posts do |t|
        t.references :author
        ^^^^^^^^^^^^^^^^^^^^ Avoid `references` in migrations; add the column and a concurrent index explicitly.
        t.belongs_to :category
        ^^^^^^^^^^^^^^^^^^^^^^ Avoid `belongs_to` in migrations; add the column and a concurrent index explicitly.
      end
    RUBY
  end

  it "does not register an offense for explicit column and concurrent index calls" do
    expect_no_offenses(<<~RUBY)
      class AddAuthorToPosts < ActiveRecord::Migration[7.1]
        disable_ddl_transaction!

        def change
          add_column :posts, :author_id, :bigint
          add_index :posts, :author_id, algorithm: :concurrently
        end
      end
    RUBY
  end
end
