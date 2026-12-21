# typed: true
# frozen_string_literal: true

require "fileutils"
require "tmpdir"
require "test_helper"
require "simplecov-lcov"

# The contract `dev coverage` reads: a line this gem skips has no `DA:`
# record in the LCOV report, so the gate never judges it. Pinned where the
# skip is produced.
transform!(RSpock::AST::Transformation)
class SimpleCov::Sorbet::LcovFormatterTest < Minitest::Test
  test "a multi-line sig and a T.type_alias block have no DA: record; the lines around them keep theirs" do
    Given "a fixture whose sig and alias bodies never ran, and the LCOV formatter writing one file under a temp root"
    dir = Dir.mktmpdir
    path = File.join(dir, "fixture.rb")
    File.write(path, <<~RUBY)
      module Fixture
        extend T::Sig

        Alias = T.type_alias do
          T.any(Integer, String)
        end

        sig do
          returns(Integer)
        end
        def self.untested
          compute
        end
      end
    RUBY
    lines = [1, 1, nil, 1, 0, nil, nil, 1, 0, nil, 1, 0, nil, nil]
    # No filters: the project's root filter would drop a fixture outside SimpleCov.root.
    unfiltered = SimpleCov::Result::FilterConfig.new(filters: [], cover_filters: [], groups: {})
    result = SimpleCov::Result.new({ path => { "lines" => lines } }, filter_config: unfiltered)
    config = SimpleCov::Formatter::LcovFormatter.config
    before = [config.report_with_single_file?, config.single_report_path]
    config.report_with_single_file = true
    config.single_report_path = File.join(dir, "lcov.info")

    When "the result is formatted"
    SimpleCov::Formatter::LcovFormatter.new.format(result)
    records = File.readlines(config.single_report_path, chomp: true).grep(/\ADA:/)

    Then "the alias (4-6) and the sig (8-10) are absent; module, extend, def and the unrun body remain"
    records == ["DA:1,1", "DA:2,1", "DA:11,1", "DA:12,0"]

    Cleanup
    config.report_with_single_file = before[0]
    config.single_report_path = before[1]
    FileUtils.remove_entry(dir)
  end
end
