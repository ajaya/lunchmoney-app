# frozen_string_literal: true

require_relative "lib/lunchmoney_app/version"

Gem::Specification.new do |spec|
  spec.name          = "lunchmoney-ruby"
  spec.version       = LunchMoneyApp::VERSION
  spec.authors       = ["Ajaya Agrawalla"]
  spec.summary       = "MCP server and CLI for the Lunch Money API"
  spec.description   = "A Model Context Protocol server and Thor CLI for the Lunch Money personal finance API."
  spec.homepage      = "https://github.com/ajaya/lunchmoney-app"
  spec.license       = "MIT"
  spec.required_ruby_version = ">= 3.4"

  spec.metadata = {
    "homepage_uri"    => spec.homepage,
    "source_code_uri" => "https://github.com/ajaya/lunchmoney-app",
    "changelog_uri"   => "https://github.com/ajaya/lunchmoney-app/blob/main/CHANGELOG.md",
    "bug_tracker_uri" => "https://github.com/ajaya/lunchmoney-app/issues",
    "rubygems_mfa_required" => "true"
  }

  spec.files         = Dir["lib/**/*.rb", "bin/*", "LICENSE", "README.md", "CHANGELOG.md"]
  spec.bindir        = "bin"
  spec.executables   = ["lunchmoney"]

  spec.add_dependency "zeitwerk", "~> 2.8"
  spec.add_dependency "dotenv",   "~> 3.2"
  spec.add_dependency "thor",     "~> 1.5"
  spec.add_dependency "sequel",   "~> 5.111"
  spec.add_dependency "sqlite3",  "~> 2.12"
  spec.add_dependency "terminal-table", "~> 4.1"
  spec.add_dependency "tty-pager",      "~> 0.14"
  spec.add_dependency "rack",   "~> 3.2"
  spec.add_dependency "puma",   "~> 8.2"
  spec.add_dependency "mcp",    "~> 1.15"
  spec.add_dependency "lunchmoney-sdk-ruby", "~> 2.9", ">= 2.9.1"

  spec.add_development_dependency "minitest",           "~> 6.1"
  spec.add_development_dependency "minitest-reporters", "~> 1.8"
  spec.add_development_dependency "mocha",              "~> 4.0"
  spec.add_development_dependency "webmock",            "~> 6.0"
  spec.add_development_dependency "rake",               "~> 13.4"
  spec.add_development_dependency "pry",                "~> 0.16"

end
