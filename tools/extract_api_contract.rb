#!/usr/bin/env ruby
# frozen_string_literal: true

# Extracts Airtable's OpenAPI contract from the public API docs and writes a
# normalized snapshot to docs/api/.contract/.
#
# Every page under https://airtable.com/developers/web/api/ embeds the full
# OpenAPI document in `window.initData.openApi` (verified 2026-07-18), so a
# single fetch captures the whole contract. The snapshot is committed; the
# contract-drift workflow re-runs this script on a schedule and any git diff
# means Airtable changed the documented API.
#
# Usage: ruby tools/extract_api_contract.rb
#
# Output layout (one file per path for reviewable diffs):
#   docs/api/.contract/root.json        openapi/info/servers/tags
#   docs/api/.contract/components.json  shared schemas
#   docs/api/.contract/field-info.json  x-airtable-fieldInfo (field type schemas)
#   docs/api/.contract/paths/*.json     one file per API path
#
# Stdlib only — no gems.

require 'net/http'
require 'json'
require 'uri'
require 'fileutils'

SOURCE_URL = 'https://airtable.com/developers/web/api/introduction'
CONTRACT_DIR = File.expand_path('../docs/api/.contract', __dir__)
MARKER = 'window.initData = '

def fetch(url, redirects_left = 3)
  raise 'too many redirects' if redirects_left.zero?

  response = Net::HTTP.get_response(URI(url))
  case response
  when Net::HTTPRedirection
    fetch(URI.join(url, response['location']).to_s, redirects_left - 1)
  when Net::HTTPSuccess
    response.body
  else
    raise "HTTP #{response.code} fetching #{url}"
  end
end

# Sort hash keys recursively so output is stable across runs and diffs are
# order-insensitive.
def normalize(value)
  case value
  when Hash  then value.sort.to_h { |k, v| [k, normalize(v)] }
  when Array then value.map { |v| normalize(v) }
  else value
  end
end

def write_json(relative_path, value)
  path = File.join(CONTRACT_DIR, relative_path)
  FileUtils.mkdir_p(File.dirname(path))
  File.write(path, JSON.pretty_generate(normalize(value)) + "\n")
end

def path_filename(api_path)
  api_path.gsub(/[{}]/, '').gsub(%r{[/.]}, '_').sub(/\A_/, '') + '.json'
end

html = fetch(SOURCE_URL)
start = html.index(MARKER)
raise "could not find #{MARKER.inspect} in #{SOURCE_URL}" unless start

start += MARKER.size
raw = html[start...html.index('</script>', start)].strip.sub(/;\z/, '')
spec = JSON.parse(raw).fetch('openApi') { raise 'initData has no openApi key' }

FileUtils.rm_rf(CONTRACT_DIR)

paths = spec.delete('paths') || {}
components = spec.delete('components') || {}
field_info = spec.delete('x-airtable-fieldInfo') || {}

write_json('root.json', spec)
write_json('components.json', components)
write_json('field-info.json', field_info)
paths.each { |api_path, operations| write_json(File.join('paths', path_filename(api_path)), operations) }

field_types = field_info.dig('publicColumnTypeSchemas', 'properties')&.size || 0
puts "Contract snapshot written to #{CONTRACT_DIR}"
puts "  paths: #{paths.size}, components: #{components.fetch('schemas', {}).size} schemas, " \
     "field types: #{field_types}"
