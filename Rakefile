require "bundler/gem_tasks"
require 'rake/testtask'

Rake::TestTask.new do |t|
  t.libs << 'test'
  t.pattern = "test/*_test.rb"
end

# Live smoke suite against the real Airtable API. Credential-gated: skips
# unless AIRTABLE_SMOKE_TOKEN and AIRTABLE_SMOKE_BASE_ID are set. Not part
# of the default task on purpose — the default suite must stay offline.
Rake::TestTask.new(:smoke) do |t|
  t.libs << 'test'
  t.pattern = "test/integration/*_test.rb"
end

task default: :test
