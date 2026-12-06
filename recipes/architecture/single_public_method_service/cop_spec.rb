# frozen_string_literal: true

require_relative "cop"

RSpec.describe RuboCop::Cop::Custom::SinglePublicMethodService, :config do
  it "registers an offense for extra public instance or class methods" do
    expect_offense(<<~RUBY)
      class PublishInvoiceService
        def initialize(invoice)
          @invoice = invoice
        end

        def call
          send_email
        end

        def send_email
        ^^^^^^^^^^^^^^ Service classes should only expose `call` (and `initialize`) publicly; make `send_email` private.
        end

        def self.helper
        ^^^^^^^^^^^^^^^ Service classes should only expose `call` (and `initialize`) publicly; make `helper` private.
        end
      end
    RUBY
  end

  it "does not register an offense when only `initialize` and `call` are public" do
    expect_no_offenses(<<~RUBY)
      class PublishInvoiceService
        def self.call(invoice)
          new(invoice).call
        end

        def initialize(invoice)
          @invoice = invoice
        end

        def call
          send_email
        end

        private

        def send_email
        end
      end
    RUBY
  end

  it "does not register an offense when a helper is hidden with `private :method_name` or `private def`" do
    expect_no_offenses(<<~RUBY)
      class PublishInvoiceService
        def call
          send_email
          log_event
        end

        def send_email
        end
        private :send_email

        private def log_event
        end
      end
    RUBY
  end
end
