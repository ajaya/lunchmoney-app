# frozen_string_literal: true

require "test_helper"
require "rack/mock"

# Exercises the HTTP app that `lunchmoney server --http` serves, through Rack.
class ServerHttpTest < Minitest::Test
  HEADERS = {
    "HTTP_HOST" => "127.0.0.1:9292",
    "HTTP_ACCEPT" => "application/json, text/event-stream",
    "CONTENT_TYPE" => "application/json"
  }.freeze

  def setup
    LunchMoneyApp::Cache.new(":memory:")
    @app = Rack::MockRequest.new(LunchMoneyApp::Server.http_app(LunchMoneyApp::Server.build))
  end

  def post(body, headers = {})
    @app.post("/mcp", HEADERS.merge(headers).merge(input: JSON.generate(body)))
  end

  def initialize_request(version)
    {
      jsonrpc: "2.0", id: 1, method: "initialize",
      params: { protocolVersion: version, capabilities: {}, clientInfo: { name: "test", version: "1" } }
    }
  end

  def test_initialize_issues_no_session
    response = post(initialize_request("2025-11-25"))

    assert_equal 200, response.status
    assert_nil response.headers["mcp-session-id"]
    assert_equal "lunchmoney", JSON.parse(response.body).dig("result", "serverInfo", "name")
  end

  # Regression: clients kept getting 400 "Invalid session ID" once the server forgot their session
  # (a restart, or mcp 0.8's SSE keepalive dropping it about 30 seconds in). With no sessions, a
  # leftover session ID cannot invalidate a request.
  def test_request_with_unknown_session_id_succeeds
    response = post(
      { jsonrpc: "2.0", id: 2, method: "tools/list" },
      "HTTP_MCP_SESSION_ID" => "8fda4385-c20f-46a2-8f1b-ad49b61d5dae",
      "HTTP_MCP_PROTOCOL_VERSION" => "2025-11-25"
    )

    assert_equal 200, response.status
    refute_includes response.body, "Invalid session ID"
    names = JSON.parse(response.body).dig("result", "tools").map { |t| t["name"] }
    assert_includes names, "get_all_transactions"
  end

  def test_stateless_2026_request_needs_no_handshake
    response = post(
      { jsonrpc: "2.0", id: 3, method: "tools/list",
        params: { _meta: {
          "io.modelcontextprotocol/protocolVersion" => "2026-07-28",
          "io.modelcontextprotocol/clientCapabilities" => {}
        } } },
      "HTTP_MCP_PROTOCOL_VERSION" => "2026-07-28",
      "HTTP_MCP_METHOD" => "tools/list"
    )

    assert_equal 200, response.status
    assert_equal LunchMoneyApp::Server.build.tools.size, JSON.parse(response.body).dig("result", "tools").size
  end

  def test_sse_stream_is_not_offered
    response = @app.get("/mcp", HEADERS.merge("HTTP_ACCEPT" => "text/event-stream"))

    assert_equal 405, response.status
  end

  def test_rejects_foreign_host
    response = post(initialize_request("2025-11-25"), "HTTP_HOST" => "evil.example")

    assert_equal 403, response.status
  end
end
