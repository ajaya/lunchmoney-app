# frozen_string_literal: true

require "test_helper"

class PathsTest < Minitest::Test
  Paths = LunchMoneyApp::Paths

  def teardown
    ENV.delete("LUNCHMONEY_CONFIG_DIR")
  end

  def test_checkout_keeps_token_in_dot_env_local
    assert Paths.checkout?
    assert_equal File.join(Paths.root, ".env.local"), Paths.token_file
  end

  def test_installed_gem_keeps_token_in_config_dir
    ENV["LUNCHMONEY_CONFIG_DIR"] = "/tmp/lm-config"
    Paths.stubs(:checkout?).returns(false)

    assert_equal "/tmp/lm-config/.env", Paths.token_file
  end

  def test_config_dir_follows_xdg_config_home
    with_env("XDG_CONFIG_HOME" => "/tmp/xdg") do
      assert_equal "/tmp/xdg/lunchmoney", Paths.config_dir
    end
  end

  def test_checkout_settings_load_before_user_config_and_defaults
    ENV["LUNCHMONEY_CONFIG_DIR"] = "/tmp/lm-config"

    assert_equal [File.join(Paths.root, ".env.local"), "/tmp/lm-config/.env", File.join(Paths.root, ".env")],
                 Paths.env_files
  end

  private

  def with_env(vars)
    saved = vars.keys.to_h { |k| [k, ENV[k]] }
    vars.each { |k, v| ENV[k] = v }
    yield
  ensure
    saved.each { |k, v| v.nil? ? ENV.delete(k) : ENV[k] = v }
  end
end
