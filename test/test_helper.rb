# typed: true
# frozen_string_literal: true

# SimpleCov must start before the gem's code loads so lib/ is tracked; the
# LCOV report (one file, coverage/lcov.info) is what `dev coverage` reads
# against the branch's diff, locally and in CI. Requiring simplecov/sorbet
# right after is the dogfood: this suite's own coverage runs through the
# extension under test, so the lines it skips are absent from that report.
# sorbet-runtime's T must exist before the config block runs.
require "sorbet-runtime"
require "simplecov"
require "simplecov-lcov"

SimpleCov::Formatter::LcovFormatter.config do |c|
  c.report_with_single_file = true
  c.single_report_path = File.expand_path("../coverage/lcov.info", __dir__)
end

SimpleCov.start do
  # T.unsafe: SimpleCov instance_evals this block against its configuration
  # object, a rebinding Sorbet cannot see statically.
  T.unsafe(self).skip("/test/")
  T.unsafe(self).formatter(SimpleCov::Formatter::MultiFormatter.new([
    SimpleCov::Formatter::HTMLFormatter,
    SimpleCov::Formatter::LcovFormatter,
  ]))
end

require "simplecov/sorbet"
require "minitest"

begin
  require "minitest/reporters"
  Minitest::Reporters.use!
rescue LoadError
  # minitest-reporters not installed
end

Minitest.autorun
