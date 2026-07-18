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
  class Configuration
    attr_accessor :logger, :on_request

    def initialize
      @logger = nil
      @on_request = nil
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
