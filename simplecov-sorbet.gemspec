# frozen_string_literal: true

lib = File.expand_path("../lib", __FILE__)
$LOAD_PATH.unshift(lib) unless $LOAD_PATH.include?(lib)
require "simplecov/sorbet/version"

Gem::Specification.new do |spec|
  spec.name          = "simplecov-sorbet"
  spec.version       = SimpleCov::Sorbet::VERSION
  spec.authors       = ["Jean-Philippe Duchesne"]
  spec.email         = ["jpduchesne89@gmail.com"]

  spec.summary       = "SimpleCov extension that skips type-level Sorbet constructs (T.type_alias, sig, T.absurd)."
  spec.description   = "Type-level Sorbet constructs read as coverage misses: multi-line T.type_alias and sig " \
    "blocks evaluate lazily or never, and T.absurd is unreachable by definition. This extension detects them " \
    "syntactically and feeds their line ranges into SimpleCov's skip machinery."
  spec.homepage      = "https://github.com/d3mlabs/simplecov-sorbet"
  spec.license       = "MIT"
  # dev:files
  rules = [["lib", true], ["lib/**/*", true], ["LICENSE.txt", true], ["LICENSE.txt/**/*", true], ["README.md", true], ["README.md/**/*", true], ["CHANGELOG.md", true], ["CHANGELOG.md/**/*", true]]
  spec.files = Dir.glob("**/*", File::FNM_DOTMATCH, base: __dir__).select do |path|
    File.file?(File.join(__dir__, path)) &&
      rules.reduce(false) { |kept, (glob, keep)| File.fnmatch?(glob, path, File::FNM_PATHNAME | File::FNM_DOTMATCH) ? keep : kept }
  end.sort
  # dev:end
  spec.require_paths = ["lib"]
  spec.required_ruby_version = ">= 3.3"

  # Runtime dependencies: the `runtime` group of dependencies.rb, rendered
  # by `dev deps update`; the development ones are its other groups.
  # dev:dependencies
  spec.add_dependency "simplecov", ">= 1.0.0", "< 2.0.0"
  spec.add_dependency "ast_transform", ">= 3.1.0", "< 4.0.0"
  spec.add_dependency "sorbet-runtime"
  # dev:end
end
