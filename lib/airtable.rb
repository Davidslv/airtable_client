require 'net/http'
require 'json'
require 'uri'
require 'openssl'
require 'delegate'

module Airtable
  # Escapes a value for safe interpolation into an Airtable formula string.
  # Airtable formulas use single-quoted strings; this escapes backslashes
  # and single quotes, then wraps the value in single quotes. Always use it
  # when a formula includes user input.
  #
  # @param value [#to_s] the raw value
  # @return [String] the quoted, escaped formula literal
  # @example
  #   formula = "{Email} = #{Airtable.escape_formula_value(user.email)}"
  #   table.select(formula: formula)
  def self.escape_formula_value(value)
    escaped = value.to_s.gsub('\\', '\\\\\\\\').gsub("'", "\\\\'")
    "'#{escaped}'"
  end
end

require 'airtable/version'
require 'airtable/configuration'
require 'airtable/resource'
require 'airtable/record'
require 'airtable/record_set'
require 'airtable/table'
require 'airtable/client'
require 'airtable/error'
require 'airtable/rate_limiter'
require 'airtable/batch_result'
