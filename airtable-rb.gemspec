lib = File.expand_path('lib', __dir__)
$LOAD_PATH.unshift(lib) unless $LOAD_PATH.include?(lib)
require 'airtable/version'

Gem::Specification.new do |spec|
  spec.name          = 'airtable-rb'
  spec.version       = Airtable::VERSION
  spec.authors       = ['David Silva']
  spec.email         = ['davidslv.london@gmail.com']
  spec.summary       = 'A resilient Ruby client for the Airtable Web API'
  spec.description   = 'Ruby client for the Airtable Web API with zero runtime dependencies: ' \
                       'persistent Net::HTTP connections, client-side rate limiting, automatic ' \
                       'retries with exponential backoff, error classification, batch operations ' \
                       'with auto-chunking, and upsert support.'
  spec.homepage      = 'https://github.com/Davidslv/airtable-rb'
  spec.license       = 'MIT'

  spec.metadata = {
    'homepage_uri' => spec.homepage,
    'source_code_uri' => spec.homepage,
    'changelog_uri' => "#{spec.homepage}/blob/main/CHANGELOG.md",
    'bug_tracker_uri' => "#{spec.homepage}/issues",
    'rubygems_mfa_required' => 'true'
  }

  spec.required_ruby_version = '>= 3.1'

  spec.files = (Dir['lib/**/*.rb'] + %w[LICENSE.txt README.md CHANGELOG.md]).select { |f| File.file?(f) }
  spec.require_paths = ['lib']

  spec.add_development_dependency 'bundler'
  # The logger stdlib gem stopped being a default gem in Ruby 4.0; only the
  # test suite requires it (the library itself never does).
  spec.add_development_dependency 'logger'
  spec.add_development_dependency 'minitest', '~> 5.25'
  spec.add_development_dependency 'rake'
  spec.add_development_dependency 'webmock', '~> 3.24'
end
