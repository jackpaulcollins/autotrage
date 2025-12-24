# frozen_string_literal: true

require "openssl"
require "base64"
require "faraday"
require "json"

# rubocop:disable Naming/AccessorMethodName

module Apis
  module Kalshi
    class Client
      DEMO_HTTP_BASE_URL = "https://demo-api.kalshi.co"
      DEMO_WS_BASE_URL = "wss://demo-api.kalshi.co"
      PROD_HTTP_BASE_URL = "https://api.elections.kalshi.com"
      PROD_WS_BASE_URL = "wss://api.elections.kalshi.com"

      RATE_LIMIT_THRESHOLD_MS = 100

      attr_reader :api_key, :private_key, :environment, :http_base_url, :ws_base_url

      def initialize(environment: :demo)
        @api_key = Rails.application.credentials.dig(:kalshi, :api_key)
        private_key_string = Rails.application.credentials.dig(:kalshi, :private_key)

        raise ArgumentError, "API key not found in credentials" unless @api_key
        raise ArgumentError, "Private key not found in credentials" unless private_key_string

        @private_key = parse_private_key(private_key_string)
        @environment = environment.to_sym
        @last_api_call = Time.now

        if @environment == :demo
          @http_base_url = DEMO_HTTP_BASE_URL
          @ws_base_url = DEMO_WS_BASE_URL
        elsif @environment == :prod
          @http_base_url = PROD_HTTP_BASE_URL
          @ws_base_url = PROD_WS_BASE_URL
        else
          raise ArgumentError, "Invalid environment. Must be :demo or :prod"
        end

        @exchange_url = "/trade-api/v2/exchange"
        @markets_url = "/trade-api/v2/markets"
        @portfolio_url = "/trade-api/v2/portfolio"
        @events_url = "/trade-api/v2/events"
      end

      def request_headers(method:, path:)
        timestamp_ms = (Time.now.to_f * 1000).to_i
        timestamp_str = timestamp_ms.to_s

        path_without_query = path.split("?").first
        msg_string = timestamp_str + method.upcase + path_without_query
        signature = sign_pss_text(msg_string)

        {
          "Content-Type" => "application/json",
          "KALSHI-ACCESS-KEY" => @api_key,
          "KALSHI-ACCESS-SIGNATURE" => signature,
          "KALSHI-ACCESS-TIMESTAMP" => timestamp_str
        }
      end

      def sign_pss_text(text)
        message = text.encode("utf-8")

        begin
          signature = @private_key.sign_pss("SHA256", message, salt_length: :digest, mgf1_hash: "SHA256")
          Base64.strict_encode64(signature)
        rescue StandardError => e
          raise ArgumentError, "RSA sign PSS failed: #{e.message}"
        end
      end

      def rate_limit
        now = Time.now
        threshold_seconds = RATE_LIMIT_THRESHOLD_MS / 1000.0

        sleep(threshold_seconds) if (now - @last_api_call) < threshold_seconds

        @last_api_call = Time.now
      end

      def raise_if_bad_response(response)
        return if (200..299).include?(response.status)

        raise Faraday::Error, "HTTP #{response.status}: #{response.body}"
      end

      def post(path, body: {})
        rate_limit

        connection = Faraday.new(url: @http_base_url) do |conn|
          conn.request :json
          conn.response :json, content_type: /\bjson$/
          conn.adapter Faraday.default_adapter
        end

        response = connection.post(path) do |req|
          req.headers = request_headers(method: "POST", path: path)
          req.body = body
        end

        raise_if_bad_response(response)
        if response.body.is_a?(String)
          JSON.parse(response.body)
        else
          response.body
        end
      end

      def get(path, params: {})
        rate_limit

        connection = Faraday.new(url: @http_base_url) do |conn|
          conn.request :url_encoded
          conn.response :json, content_type: /\bjson$/
          conn.adapter Faraday.default_adapter
        end

        response = connection.get(path) do |req|
          req.headers = request_headers(method: "GET", path: path)
          req.params = params.compact
        end

        raise_if_bad_response(response)
        if response.body.is_a?(String)
          JSON.parse(response.body)
        else
          response.body
        end
      end

      def delete(path, params: {})
        rate_limit

        connection = Faraday.new(url: @http_base_url) do |conn|
          conn.request :url_encoded
          conn.response :json, content_type: /\bjson$/
          conn.adapter Faraday.default_adapter
        end

        response = connection.delete(path) do |req|
          req.headers = request_headers(method: "DELETE", path: path)
          req.params = params.compact
        end

        raise_if_bad_response(response)
        if response.body.is_a?(String)
          JSON.parse(response.body)
        else
          response.body
        end
      end

      def get_balance
        get("#{@portfolio_url}/balance")
      end

      def get_exchange_status
        get("#{@exchange_url}/status")
      end

      def get_trades(ticker: nil, limit: nil, cursor: nil, max_ts: nil, min_ts: nil)
        params = {
          ticker: ticker,
          limit: limit,
          cursor: cursor,
          max_ts: max_ts,
          min_ts: min_ts
        }.compact

        get("#{@markets_url}/trades", params: params)
      end

      def get_event(event_ticker:)
        get("#{@events_url}/#{event_ticker}")
      end

      def get_open_markets_for_series(series_ticker:, status: "open", mve_filter: "exclude", limit: 200)
        params = {
          series_ticker: series_ticker,
          status: status,
          mve_filter: mve_filter,
          limit: limit
        }.compact

        get(@markets_url, params: params)
      end

      def get_market(ticker:)
        get("#{@markets_url}/#{ticker}")
      end

      def get_events(series_ticker: nil, limit: 200)
        params = {
          limit: limit,
          series_ticker: series_ticker
        }.compact

        get(@events_url, params: params)
      end

      private

      def parse_private_key(private_key_string)
        OpenSSL::PKey::RSA.new(private_key_string)
      rescue StandardError => e
        raise ArgumentError, "Failed to parse private key: #{e.message}"
      end
    end
  end
end

# rubocop:enable Naming/AccessorMethodName
