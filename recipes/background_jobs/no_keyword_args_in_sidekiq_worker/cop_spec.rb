# frozen_string_literal: true

require_relative "cop"

RSpec.describe RuboCop::Cop::Custom::NoKeywordArgsInSidekiqWorker, :config do
  it "registers an offense for keyword arguments in a `Sidekiq::Job` worker" do
    expect_offense(<<~RUBY)
      class SyncWorker
        include Sidekiq::Job

        def perform(user_id:, force: false)
                    ^^^^^^^^ Do not use keyword arguments in Sidekiq worker `perform` methods; JSON serialization turns keys into strings.
                              ^^^^^^^^^^^^ Do not use keyword arguments in Sidekiq worker `perform` methods; JSON serialization turns keys into strings.
        end
      end
    RUBY
  end

  it "registers an offense for double-splat keyword args in a `Sidekiq::Worker`" do
    expect_offense(<<~RUBY)
      class SyncWorker
        include Sidekiq::Worker

        def perform(user_id, **opts)
                             ^^^^^^ Do not use keyword arguments in Sidekiq worker `perform` methods; JSON serialization turns keys into strings.
        end
      end
    RUBY
  end

  it "does not register an offense for positional arguments and an options hash" do
    expect_no_offenses(<<~RUBY)
      class SyncWorker
        include Sidekiq::Job

        def perform(user_id, options = {})
        end
      end
    RUBY
  end

  it "does not register an offense for non-Sidekiq classes" do
    expect_no_offenses(<<~RUBY)
      class PlainService
        def perform(user_id:)
        end
      end
    RUBY
  end
end
