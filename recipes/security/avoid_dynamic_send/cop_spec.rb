# frozen_string_literal: true

require_relative "cop"

RSpec.describe RuboCop::Cop::Custom::AvoidDynamicSend, :config do
  it "registers an offense for dynamic `send` and `public_send`" do
    expect_offense(<<~RUBY)
      exporter.public_send(format_name)
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Avoid calling `public_send` with a dynamic method name; use a literal symbol/string or explicit `case` dispatch.
      record.send("export_\#{kind}")
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Avoid calling `send` with a dynamic method name; use a literal symbol/string or explicit `case` dispatch.
    RUBY
  end

  it "does not register an offense when the method name is a literal symbol or string" do
    expect_no_offenses(<<~RUBY)
      exporter.public_send(:csv)
      exporter.send("json")
    RUBY
  end
end
