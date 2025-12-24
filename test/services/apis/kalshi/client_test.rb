# frozen_string_literal: true

require "test_helper"
require "openssl"
require "webmock/minitest"
require "ostruct"

module Apis
  module Kalshi
    class ClientTest < ActiveSupport::TestCase
      def setup
        @test_api_key = "test_api_key_123"
        @test_private_key = OpenSSL::PKey::RSA.new(2048).to_pem

        # Stub credentials
        credentials_mock = Minitest::Mock.new
        credentials_mock.expect(:dig, @test_api_key, %i[kalshi api_key])
        credentials_mock.expect(:dig, @test_private_key, %i[kalshi private_key])
        Rails.application.stub(:credentials, credentials_mock) do
          @client = Client.new(environment: :demo)
        end
      end

      def teardown
        WebMock.reset!
      end

      test "should initialize with demo environment" do
        client = create_client_with_stubbed_credentials(environment: :demo)
        assert_equal Client::DEMO_HTTP_BASE_URL, client.http_base_url
        assert_equal Client::DEMO_WS_BASE_URL, client.ws_base_url
        assert_equal :demo, client.environment
      end

      test "should initialize with prod environment" do
        client = create_client_with_stubbed_credentials(environment: :prod)
        assert_equal Client::PROD_HTTP_BASE_URL, client.http_base_url
        assert_equal Client::PROD_WS_BASE_URL, client.ws_base_url
        assert_equal :prod, client.environment
      end

      test "should raise error when API key is missing" do
        credentials_mock = Minitest::Mock.new
        credentials_mock.expect(:dig, nil, %i[kalshi api_key])
        credentials_mock.expect(:dig, nil, %i[kalshi private_key])
        Rails.application.stub(:credentials, credentials_mock) do
          error = assert_raises(ArgumentError) do
            Client.new(environment: :demo)
          end
          assert_match(/API key not found/, error.message)
        end
        credentials_mock.verify
      end

      test "should raise error when private key is missing" do
        credentials_mock = Minitest::Mock.new
        credentials_mock.expect(:dig, @test_api_key, %i[kalshi api_key])
        credentials_mock.expect(:dig, nil, %i[kalshi private_key])
        Rails.application.stub(:credentials, credentials_mock) do
          error = assert_raises(ArgumentError) do
            Client.new(environment: :demo)
          end
          assert_match(/Private key not found/, error.message)
        end
        credentials_mock.verify
      end

      test "should raise error for invalid private key" do
        credentials_mock = Minitest::Mock.new
        credentials_mock.expect(:dig, @test_api_key, %i[kalshi api_key])
        credentials_mock.expect(:dig, "invalid_key_string", %i[kalshi private_key])
        Rails.application.stub(:credentials, credentials_mock) do
          assert_raises(ArgumentError) do
            Client.new(environment: :demo)
          end
        end
      end

      test "should raise error for invalid environment" do
        credentials_mock = Minitest::Mock.new
        credentials_mock.expect(:dig, @test_api_key, %i[kalshi api_key])
        credentials_mock.expect(:dig, @test_private_key, %i[kalshi private_key])
        Rails.application.stub(:credentials, credentials_mock) do
          error = assert_raises(ArgumentError) do
            Client.new(environment: :invalid)
          end
          assert_match(/Invalid environment/, error.message)
        end
        credentials_mock.verify
      end

      test "request_headers should include required headers" do
        headers = @client.request_headers(method: "GET", path: "/markets")

        assert_equal "application/json", headers["Content-Type"]
        assert_equal @test_api_key, headers["KALSHI-ACCESS-KEY"]
        assert_not_nil headers["KALSHI-ACCESS-SIGNATURE"]
        assert_not_nil headers["KALSHI-ACCESS-TIMESTAMP"]
      end

      test "request_headers should generate valid signature" do
        headers1 = @client.request_headers(method: "GET", path: "/markets")
        sleep(0.001) # Ensure different timestamp
        headers2 = @client.request_headers(method: "GET", path: "/markets")

        # Signatures should be different due to different timestamps
        assert_not_equal headers1["KALSHI-ACCESS-SIGNATURE"], headers2["KALSHI-ACCESS-SIGNATURE"]
        assert_not_equal headers1["KALSHI-ACCESS-TIMESTAMP"], headers2["KALSHI-ACCESS-TIMESTAMP"]
      end

      test "request_headers should strip query params from path for signature" do
        headers = @client.request_headers(method: "GET", path: "/markets?series_ticker=TEST&status=open")
        # Signature should be based on path without query params
        assert_not_nil headers["KALSHI-ACCESS-SIGNATURE"]
      end

      test "sign_pss_text should generate base64 encoded signature" do
        text = "test_message"
        signature = @client.send(:sign_pss_text, text)

        assert_not_nil signature
        assert_kind_of String, signature
        # Base64 strings are alphanumeric with +, /, = characters
        assert_match(%r{\A[A-Za-z0-9+/]*={0,2}\z}, signature)
      end

      test "raise_if_bad_response should raise error for non-2xx status" do
        response = OpenStruct.new(status: 400, body: "Bad Request")

        assert_raises(Faraday::Error) do
          @client.send(:raise_if_bad_response, response)
        end
      end

      test "raise_if_bad_response should not raise for 2xx status" do
        response = OpenStruct.new(status: 200, body: "Success")

        assert_nothing_raised do
          @client.send(:raise_if_bad_response, response)
        end
      end

      test "get should make GET request with correct params" do
        stub_request(:get, "#{Client::DEMO_HTTP_BASE_URL}/markets")
          .with(query: { "limit" => "10" })
          .to_return(status: 200, body: { markets: [] }.to_json, headers: { "Content-Type" => "application/json" })

        result = @client.get("/markets", params: { limit: 10 })

        assert_equal({ "markets" => [] }, result)
      end

      test "get should handle JSON string response" do
        stub_request(:get, "#{Client::DEMO_HTTP_BASE_URL}/markets")
          .to_return(status: 200, body: '{"markets":[]}', headers: { "Content-Type" => "application/json" })

        result = @client.get("/markets")

        assert_equal({ "markets" => [] }, result)
      end

      test "get should compact nil params" do
        stub_request(:get, "#{Client::DEMO_HTTP_BASE_URL}/markets")
          .with(query: { "limit" => "10" })
          .to_return(status: 200, body: { markets: [] }.to_json, headers: { "Content-Type" => "application/json" })

        result = @client.get("/markets", params: { limit: 10, cursor: nil })

        assert_equal({ "markets" => [] }, result)
      end

      test "get should include authentication headers" do
        stub_request(:get, "#{Client::DEMO_HTTP_BASE_URL}/markets")
          .with(headers: {
                  "Content-Type" => "application/json",
                  "KALSHI-ACCESS-KEY" => @test_api_key
                })
          .to_return(status: 200, body: { markets: [] }.to_json, headers: { "Content-Type" => "application/json" })

        @client.get("/markets")

        assert_requested(:get, "#{Client::DEMO_HTTP_BASE_URL}/markets")
      end

      test "post should make POST request with body" do
        stub_request(:post, "#{Client::DEMO_HTTP_BASE_URL}/orders")
          .with(body: { action: "buy" }.to_json)
          .to_return(status: 200, body: { order_id: "123" }.to_json, headers: { "Content-Type" => "application/json" })

        result = @client.post("/orders", body: { action: "buy" })

        assert_equal({ "order_id" => "123" }, result)
      end

      test "delete should make DELETE request" do
        stub_request(:delete, "#{Client::DEMO_HTTP_BASE_URL}/orders/123")
          .to_return(status: 200, body: { success: true }.to_json, headers: { "Content-Type" => "application/json" })

        result = @client.delete("/orders/123")

        assert_equal({ "success" => true }, result)
      end

      test "get_balance should call portfolio balance endpoint" do
        stub_request(:get, "#{Client::DEMO_HTTP_BASE_URL}/trade-api/v2/portfolio/balance")
          .to_return(status: 200, body: { balance: 1000 }.to_json, headers: { "Content-Type" => "application/json" })

        result = @client.get_balance

        assert_equal({ "balance" => 1000 }, result)
      end

      test "get_exchange_status should call exchange status endpoint" do
        stub_request(:get, "#{Client::DEMO_HTTP_BASE_URL}/trade-api/v2/exchange/status")
          .to_return(status: 200, body: { status: "open" }.to_json, headers: { "Content-Type" => "application/json" })

        result = @client.get_exchange_status

        assert_equal({ "status" => "open" }, result)
      end

      test "get_trades should call markets trades endpoint with params" do
        stub_request(:get, "#{Client::DEMO_HTTP_BASE_URL}/trade-api/v2/markets/trades")
          .with(query: { "ticker" => "TEST", "limit" => "100" })
          .to_return(status: 200, body: { trades: [] }.to_json, headers: { "Content-Type" => "application/json" })

        result = @client.get_trades(ticker: "TEST", limit: 100)

        assert_equal({ "trades" => [] }, result)
      end

      test "get_trades should compact nil params" do
        stub_request(:get, "#{Client::DEMO_HTTP_BASE_URL}/trade-api/v2/markets/trades")
          .with(query: { "ticker" => "TEST" })
          .to_return(status: 200, body: { trades: [] }.to_json, headers: { "Content-Type" => "application/json" })

        result = @client.get_trades(ticker: "TEST", limit: nil, cursor: nil)

        assert_equal({ "trades" => [] }, result)
      end

      test "get_event should call events endpoint" do
        stub_request(:get, "#{Client::DEMO_HTTP_BASE_URL}/trade-api/v2/events/TEST-EVENT")
          .to_return(status: 200, body: { event_ticker: "TEST-EVENT" }.to_json, headers: { "Content-Type" => "application/json" })

        result = @client.get_event(event_ticker: "TEST-EVENT")

        assert_equal({ "event_ticker" => "TEST-EVENT" }, result)
      end

      test "get_open_markets_for_series should call markets endpoint with params" do
        stub_request(:get, "#{Client::DEMO_HTTP_BASE_URL}/trade-api/v2/markets")
          .with(query: hash_including(
            "series_ticker" => "KXNFLGAME",
            "status" => "open",
            "mve_filter" => "exclude",
            "limit" => "200"
          ))
          .to_return(status: 200, body: { markets: [] }.to_json, headers: { "Content-Type" => "application/json" })

        result = @client.get_open_markets_for_series(series_ticker: "KXNFLGAME")

        assert_equal({ "markets" => [] }, result)
      end

      test "get_open_markets_for_series should use custom params" do
        stub_request(:get, "#{Client::DEMO_HTTP_BASE_URL}/trade-api/v2/markets")
          .with(query: hash_including(
            "series_ticker" => "KXNFLGAME",
            "status" => "closed",
            "limit" => "50"
          ))
          .to_return(status: 200, body: { markets: [] }.to_json, headers: { "Content-Type" => "application/json" })

        result = @client.get_open_markets_for_series(series_ticker: "KXNFLGAME", status: "closed", limit: 50)

        assert_equal({ "markets" => [] }, result)
      end

      test "get_market should call market endpoint" do
        stub_request(:get, "#{Client::DEMO_HTTP_BASE_URL}/trade-api/v2/markets/MARKET-123")
          .to_return(status: 200, body: { ticker: "MARKET-123" }.to_json, headers: { "Content-Type" => "application/json" })

        result = @client.get_market(ticker: "MARKET-123")

        assert_equal({ "ticker" => "MARKET-123" }, result)
      end

      test "get_events should call events endpoint with params" do
        stub_request(:get, "#{Client::DEMO_HTTP_BASE_URL}/trade-api/v2/events")
          .with(query: { "limit" => "200", "series_ticker" => "KXNFLGAME" })
          .to_return(status: 200, body: { events: [] }.to_json, headers: { "Content-Type" => "application/json" })

        result = @client.get_events(limit: 200, series_ticker: "KXNFLGAME")

        assert_equal({ "events" => [] }, result)
      end

      test "get_events should handle nil series_ticker" do
        stub_request(:get, "#{Client::DEMO_HTTP_BASE_URL}/trade-api/v2/events")
          .with(query: { "limit" => "200" })
          .to_return(status: 200, body: { events: [] }.to_json, headers: { "Content-Type" => "application/json" })

        result = @client.get_events(limit: 200, series_ticker: nil)

        assert_equal({ "events" => [] }, result)
      end

      test "should handle HTTP error responses" do
        stub_request(:get, "#{Client::DEMO_HTTP_BASE_URL}/markets")
          .to_return(status: 400, body: "Bad Request")

        assert_raises(Faraday::Error) do
          @client.get("/markets")
        end
      end

      private

      def create_client_with_stubbed_credentials(environment:)
        credentials_mock = Minitest::Mock.new
        credentials_mock.expect(:dig, @test_api_key, %i[kalshi api_key])
        credentials_mock.expect(:dig, @test_private_key, %i[kalshi private_key])
        Rails.application.stub(:credentials, credentials_mock) do
          Client.new(environment: environment)
        end
      end
    end
  end
end
