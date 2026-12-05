# frozen_string_literal: true

require_relative "cop"

RSpec.describe RuboCop::Cop::Custom::AvoidDependentDestroy, :config do
  it "registers an offense for `has_many` with `dependent: :destroy`" do
    expect_offense(<<~RUBY)
      class Post < ApplicationRecord
        has_many :comments, dependent: :destroy
                            ^^^^^^^^^^^^^^^^^^^ Avoid `dependent: :destroy`; prefer a database foreign key constraint or explicit async cleanup.
      end
    RUBY
  end

  it "registers an offense for `belongs_to` with `dependent: :destroy` and other options" do
    expect_offense(<<~RUBY)
      class Profile < ApplicationRecord
        belongs_to :account, optional: true, dependent: :destroy
                                             ^^^^^^^^^^^^^^^^^^^ Avoid `dependent: :destroy`; prefer a database foreign key constraint or explicit async cleanup.
      end
    RUBY
  end

  it "does not register an offense for `dependent: :delete_all` or `dependent: :nullify`" do
    expect_no_offenses(<<~RUBY)
      class Post < ApplicationRecord
        has_many :comments, dependent: :delete_all
        has_one :summary, dependent: :nullify
      end
    RUBY
  end

  it "does not register an offense when `dependent:` is omitted" do
    expect_no_offenses(<<~RUBY)
      class Post < ApplicationRecord
        has_many :comments
      end
    RUBY
  end
end
