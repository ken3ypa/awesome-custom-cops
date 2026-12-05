# frozen_string_literal: true

require_relative "cop"

RSpec.describe RuboCop::Cop::Custom::NoDirChdir, :config do
  it "registers an offense for `Dir.chdir`" do
    expect_offense(<<~RUBY)
      Dir.chdir("/tmp") { run_command }
      ^^^^^^^^^^^^^^^^^ Avoid `Dir.chdir`; it mutates process-global state and is not thread-safe. Pass `chdir:` to `Open3` or `system` instead.
    RUBY
  end

  it "registers an offense for `::Dir.chdir`" do
    expect_offense(<<~RUBY)
      ::Dir.chdir(workdir)
      ^^^^^^^^^^^^^^^^^^^^ Avoid `Dir.chdir`; it mutates process-global state and is not thread-safe. Pass `chdir:` to `Open3` or `system` instead.
    RUBY
  end

  it "does not register an offense for `Open3.capture3` with `chdir:`" do
    expect_no_offenses(<<~RUBY)
      Open3.capture3("ls", chdir: "/tmp")
    RUBY
  end
end
