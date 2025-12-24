# frozen_string_literal: true

require "minitest/autorun"
require "sidekiq/testing"

ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"
require "webmock/minitest"

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all

    alias refute_changes assert_no_changes
  end
end

# Configure WebMock to allow local connections for system tests
WebMock.disable_net_connect!(allow_localhost: true)
