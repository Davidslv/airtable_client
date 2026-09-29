class AirtableClient
  # Process-global gem configuration, set through {AirtableClient.configure}.
  #
  # @example
  #   AirtableClient.configure do |config|
  #     config.logger = Rails.logger
  #     config.on_request = ->(event) { StatsD.increment('airtable.request', tags: event) }
  #     config.batch_size = 10
  #   end
  class Configuration
    # Records per request for batch operations — Airtable's long-documented
    # per-request maximum.
    DEFAULT_BATCH_SIZE = 10

    # Any object responding to +debug+/+info+/+warn+ (e.g. a +::Logger+).
    # When nil (the default), info and warn messages are written to $stderr
    # and debug messages (connection lifecycle) are suppressed.
    #
    # @return [Object, nil]
    attr_accessor :logger

    # Optional callable invoked after every API response — the hook for
    # wiring metrics (StatsD, OpenTelemetry, NewRelic, ...). Receives one
    # event hash: +{ status_code:, table:, http_method:, duration_ms:,
    # request_body_size:, response_body_size:, error_type:, error_message: }+.
    #
    # @return [#call, nil]
    attr_accessor :on_request

    # How many records batch operations send per request (default
    # {DEFAULT_BATCH_SIZE}). The current API docs no longer state the cap,
    # so this is configurable — verify empirically before raising it, as
    # oversized batches are rejected by the API.
    #
    # @return [Integer]
    attr_reader :batch_size

    def initialize
      @logger = nil
      @on_request = nil
      @batch_size = DEFAULT_BATCH_SIZE
    end

    # @param value [Integer] a positive number of records per batch request
    # @raise [ArgumentError] unless value is a positive Integer
    def batch_size=(value)
      unless value.is_a?(Integer) && value.positive?
        raise ArgumentError, "batch_size must be a positive Integer, got #{value.inspect}"
      end

      @batch_size = value
    end
  end

  class << self
    # @return [Configuration] the process-global configuration
    def configuration
      @configuration ||= Configuration.new
    end

    # Yields the global configuration for setup.
    #
    # @yieldparam config [Configuration]
    # @example
    #   AirtableClient.configure { |config| config.logger = Logger.new($stdout) }
    def configure
      yield(configuration)
    end

    # Restores the default configuration. Mainly useful in tests.
    def reset_configuration!
      @configuration = Configuration.new
    end
  end
end
