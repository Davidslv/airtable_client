module Airtable
  # Entry point to the library. Holds the access token and builds {Table}
  # instances.
  #
  # @example
  #   client = Airtable::Client.new(ENV.fetch('AIRTABLE_ACCESS_TOKEN'))
  #   table  = client.table('appXXXXXXXXXXXXXX', 'Table Name')
  #   table.all
  class Client
    # @param api_key [String] an Airtable personal access token
    # @param timeout [Integer] HTTP open/read/write timeout in seconds for
    #   tables built by this client
    def initialize(api_key, timeout: Resource::DEFAULT_TIMEOUT)
      @api_key = api_key
      @timeout = timeout
    end

    # Builds a {Table} for one table in one base.
    #
    # @param app_token [String] the base id, e.g. +"appXXXXXXXXXXXXXX"+
    # @param worksheet_name [String] the table name (or table id)
    # @return [Table] a new Table — not thread-safe, so build one per thread
    def table(app_token, worksheet_name)
      Table.new(@api_key, app_token, worksheet_name, timeout: @timeout)
    end
  end
end
