module Airtable
  # Global gem configuration.
  #
  #   Airtable.configure do |config|
  #     config.logger = Rails.logger
  #     config.on_request = ->(event) { StatsD.increment('airtable.request', tags: event) }
  #   end
  #
  # logger: any object responding to debug/info/warn (e.g. a ::Logger).
  #   When nil (the default), info and warn messages are written to $stderr
  #   and debug messages are suppressed.
  #
  # on_request: an optional callable invoked after every API response with an
  #   event hash: { status_code:, table:, http_method:, duration_ms:,
  #   request_body_size:, response_body_size:, error_type:, error_message: }.
  #   Use it to wire metrics/instrumentation (NewRelic, StatsD, OpenTelemetry, ...).
  #
  # batch_size: how many records batch operations send per request (default 10,
  #   Airtable's long-documented per-request maximum). The current API docs no
  #   longer state the cap, so this is configurable — verify empirically before
  #   raising it, as oversized batches are rejected by the API.
  class Configuration
    DEFAULT_BATCH_SIZE = 10

    attr_accessor :logger, :on_request
    attr_reader :batch_size

    def initialize
      @logger = nil
      @on_request = nil
      @batch_size = DEFAULT_BATCH_SIZE
    end

    def batch_size=(value)
      unless value.is_a?(Integer) && value.positive?
        raise ArgumentError, "batch_size must be a positive Integer, got #{value.inspect}"
      end

      @batch_size = value
    end
  end

  class << self
    def configuration
      @configuration ||= Configuration.new
    end

    def configure
      yield(configuration)
    end

    def reset_configuration!
      @configuration = Configuration.new
    end
  end
end
