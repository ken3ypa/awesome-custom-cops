# frozen_string_literal: true

require_relative "cop"

RSpec.describe RuboCop::Cop::Custom::RequireIdempotentWorker, :config do
  it "registers an offense when a Sidekiq worker does not declare `idempotent!`" do
    expect_offense(<<~RUBY)
      class SyncWorker
            ^^^^^^^^^^ Declare `idempotent!` on Sidekiq workers, or disable this cop with a comment explaining why retries are unsafe.
        include Sidekiq::Job

        def perform(user_id)
        end
      end
    RUBY
  end

  it "does not register an offense when `idempotent!` is declared" do
    expect_no_offenses(<<~RUBY)
      class SyncWorker
        include Sidekiq::Job

        idempotent!

        def perform(user_id)
        end
      end
    RUBY
  end

  it "does not register an offense for non-Sidekiq classes" do
    expect_no_offenses(<<~RUBY)
      class PlainService
        def perform(user_id)
        end
      end
    RUBY
  end
end
