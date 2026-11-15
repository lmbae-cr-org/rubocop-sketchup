# frozen_string_literal: true

require 'spec_helper'

describe RuboCop::Cop::SketchupSuggestions::HtmlDialogInterpolation, :config do

  it 'does not register an offense for a double-quoted string without interpolation' do
    expect_no_offenses(<<~RUBY)
      dialog.execute_script("updateName('Wall')")
    RUBY
  end

  it 'does not register an offense for a single-quoted string' do
    expect_no_offenses(<<~RUBY)
      @dialog.execute_script('refresh()')
    RUBY
  end

  it 'does not register an offense when passing a variable' do
    expect_no_offenses(<<~RUBY)
      script = "updateName(\#{name.to_json})"
      dialog.execute_script(script)
    RUBY
  end

  it 'does not register an offense for other methods' do
    expect_no_offenses(<<~RUBY)
      dialog.set_html("<p>Hello</p>")
    RUBY
  end

  ['dialog', '@dialog', 'self', nil].each do |receiver|
    call = receiver ? "#{receiver}.execute_script" : 'execute_script'

    context "with #{receiver || 'an implicit receiver'}" do
      it 'registers an offense for an interpolated string' do
        expect_offense(<<~RUBY)
          #{call}("updateName('\#{name}')")
          #{'^' * (call.length + 25)} Avoid building JavaScript with string interpolation in [...]
        RUBY
      end

      context 'with an allowed receiver' do
        let(:cop_config) { { 'AllowedReceivers' => [receiver || 'self'] } }

        it 'does not register an offense' do
          expect_no_offenses(<<~RUBY)
            #{call}("updateName('\#{name}')")
          RUBY
        end
      end

      context 'with a different allowed receiver' do
        let(:cop_config) { { 'AllowedReceivers' => ['trusted_dialog'] } }

        it 'registers an offense' do
          expect_offense(<<~RUBY)
            #{call}("updateName('\#{name}')")
            #{'^' * (call.length + 25)} Avoid building JavaScript with string interpolation in [...]
          RUBY
        end
      end
    end
  end
end
