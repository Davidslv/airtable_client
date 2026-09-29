require 'net/http'
require 'json'
require 'uri'
require 'openssl'
require 'delegate'

# Entry point to the library. Holds the access token and builds {Table}
# instances.
#
# @example
#   client = AirtableClient.new(ENV.fetch('AIRTABLE_ACCESS_TOKEN'))
#   table  = client.table('appXXXXXXXXXXXXXX', 'Table Name')
#   table.all
class AirtableClient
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

  # Escapes a value for safe interpolation into an Airtable formula string.
  # Airtable formulas use single-quoted strings; this escapes backslashes
  # and single quotes, then wraps the value in single quotes. Always use it
  # when a formula includes user input.
  #
  # @param value [#to_s] the raw value
  # @return [String] the quoted, escaped formula literal
  # @example
  #   formula = "{Email} = #{AirtableClient.escape_formula_value(user.email)}"
  #   table.select(formula: formula)
  def self.escape_formula_value(value)
    escaped = value.to_s.gsub('\\', '\\\\\\\\').gsub("'", "\\\\'")
    "'#{escaped}'"
  end
end

require 'airtable_client/version'
require 'airtable_client/configuration'
require 'airtable_client/resource'
require 'airtable_client/record'
require 'airtable_client/record_set'
require 'airtable_client/table'
require 'airtable_client/error'
require 'airtable_client/rate_limiter'
require 'airtable_client/batch_result'
