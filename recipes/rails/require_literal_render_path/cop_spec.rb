# frozen_string_literal: true

require_relative "cop"

RSpec.describe RuboCop::Cop::Custom::RequireLiteralRenderPath, :config do
  it "registers an offense for interpolated or variable render paths" do
    expect_offense(<<~RUBY)
      render "widgets/\#{kind}"
             ^^^^^^^^^^^^^^^^^ Use a literal string or symbol for the `render` template/partial path so template usages stay greppable.
      render template_name
             ^^^^^^^^^^^^^ Use a literal string or symbol for the `render` template/partial path so template usages stay greppable.
    RUBY
  end

  it "registers an offense for dynamic `partial:` or `template:` values" do
    expect_offense(<<~RUBY)
      render partial: "cards/\#{type}", locals: { item: item }
                      ^^^^^^^^^^^^^^^ Use a literal string or symbol for the `render` template/partial path so template usages stay greppable.
      render_to_string template: path_var
                                 ^^^^^^^^ Use a literal string or symbol for the `render` template/partial path so template usages stay greppable.
    RUBY
  end

  it "does not register an offense for literal paths or non-path options" do
    expect_no_offenses(<<~RUBY)
      render "widgets/chart"
      render :show
      render partial: "widgets/chart", locals: { data: @data }
      render json: @user, status: :ok
    RUBY
  end
end
