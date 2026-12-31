# frozen_string_literal: true

module LunchMoneyApp
  # Where the CLI reads settings and saves the API token.
  #
  # From a git checkout (a Gemfile next to bin/), the token lives in the checkout's .env.local,
  # as before. An installed gem cannot write into its own directory, so it keeps the token in
  # the user's config directory: $LUNCHMONEY_CONFIG_DIR, else $XDG_CONFIG_HOME/lunchmoney,
  # else ~/.config/lunchmoney (where the cache already lives).
  module Paths
    module_function

    def root
      File.expand_path("../..", __dir__)
    end

    def checkout?
      File.file?(File.join(root, "Gemfile"))
    end

    def config_dir
      ENV.fetch("LUNCHMONEY_CONFIG_DIR") do
        File.join(ENV.fetch("XDG_CONFIG_HOME") { File.join(Dir.home, ".config") }, "lunchmoney")
      end
    end

    # The file `lunchmoney login` writes and `lunchmoney logout` clears.
    def token_file
      checkout? ? File.join(root, ".env.local") : File.join(config_dir, ".env")
    end

    # Loaded in order; the first file to set a variable wins, and real environment variables win over all.
    def env_files
      [File.join(root, ".env.local"), File.join(config_dir, ".env"), File.join(root, ".env")].uniq
    end
  end
end
