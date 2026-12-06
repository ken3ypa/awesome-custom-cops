# frozen_string_literal: true

require_relative "cop"

RSpec.describe RuboCop::Cop::Custom::ForbidLegacySuperclass, :config do
  let(:cop_config) { { "ForbiddenSuperclasses" => %w[LegacyBaseController Admin::OldController] } }

  it "registers an offense when inheriting from a forbidden superclass" do
    expect_offense(<<~RUBY)
      class ReportsController < LegacyBaseController
                                ^^^^^^^^^^^^^^^^^^^^ Do not inherit from deprecated `LegacyBaseController`; use the replacement base class instead.
      end
    RUBY
  end

  it "registers an offense for namespaced forbidden superclasses" do
    expect_offense(<<~RUBY)
      class UsersController < Admin::OldController
                              ^^^^^^^^^^^^^^^^^^^^ Do not inherit from deprecated `Admin::OldController`; use the replacement base class instead.
      end
    RUBY
  end

  it "does not register an offense for allowed superclasses or classes without one" do
    expect_no_offenses(<<~RUBY)
      class ReportsController < ApplicationController
      end

      class PlainObject
      end
    RUBY
  end
end
