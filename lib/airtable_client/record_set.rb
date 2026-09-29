class AirtableClient

  # One page of query results: the records plus the pagination offset for
  # the next page. Delegates array behaviour to {#records}, so it can be
  # iterated and indexed directly.
  #
  # @example
  #   page = table.records(limit: 50)
  #   page.each { |record| ... }
  #   next_page = table.records(offset: page.offset) if page.offset
  class RecordSet < SimpleDelegator

    # @return [Array<Record>] the records in this page
    attr_reader :records

    # @return [String, nil] pass to the next query's +offset:+ option to
    #   fetch the following page; nil on the last page
    attr_reader :offset

    # @param results [Hash] a parsed list-records response,
    #   e.g. +{ "records" => [...], "offset" => "itr..." }+
    def initialize(results)
      # Parse records
      @records = results && results["records"] ?
        results["records"].map { |r| Record.new(r["fields"].merge("id" => r["id"])) } : []
      # Store offset
      @offset = results["offset"] if results
      # Assign delegation object
      __setobj__(@records)
    end

  end # Record

end # Airtable