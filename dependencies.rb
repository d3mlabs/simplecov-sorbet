# typed: false
# frozen_string_literal: true

# The gem's dependencies and the repo's toolchain, for d3mlabs' dev tool:
# the Ruby pin is provisioned (shadowenv) for `dev` commands; the gem rows
# are rendered into simplecov-sorbet.gemspec's `# dev:dependencies` region
# (the `runtime` group, which the simplecov-sorbet target consumes) and the
# Gemfile (every other group), and locked into Gemfile.lock. Contributors
# without dev use the committed renders and .ruby-version.
require "dev/deps"

Dev::Deps.define do
  ruby "4.0.6", tap: "d3mlabs/d3mlabs"

  # What the gem runs on. simplecov ^1.0: Directive.disabled_ranges is the
  # seam this gem extends. ast_transform ^3.1: AbstractAnalysis +
  # ASTTransform.parse (Prism-backed). sorbet-runtime backs the inline sigs;
  # the audience is Sorbet codebases, so it is already in their bundle.
  group :runtime do
    gem "simplecov", "^1.0"
    gem "ast_transform", "^3.1"
    gem "sorbet-runtime"
  end

  group :test do
    gem "minitest", "^5.14"
    gem "minitest-reporters", "^1.4"
    gem "rake", "^13.0"
    gem "rspock", "^3.0"
    gem "simplecov-lcov", "^0.9"
  end

  # The org tier (inherits rubocop-shopify, brings rubocop-sorbet).
  group :style do
    gem "rubocop-d3mlabs", "^1.0", require: false
  end

  group :typecheck do
    gem "sorbet", require: false
    gem "tapioca", require: false
  end
end
