class AirtableClient
  # The outcome of a batch operation ({Table#create_batch},
  # {Table#update_batch}, {Table#destroy_batch}, {Table#upsert}).
  #
  # Batch operations send one request per chunk of
  # {Configuration#batch_size} records and never raise on per-chunk API
  # errors — successes and failures are collected here so the caller decides
  # how to handle partial failure.
  #
  # @example
  #   result = table.create_batch(records)
  #   unless result.all_succeeded?
  #     result.failures.each { |f| retry_later(f[:record], f[:error]) }
  #   end
  class BatchResult
    # @return [Array<Record>] records the API accepted (for destroy_batch:
    #   the raw response hashes of deleted records)
    attr_reader :successes

    # @return [Array<Hash>] one +{ record:, error: }+ hash per failed input;
    #   +:record+ is the original input (a {Record} or, for destroy_batch,
    #   an id string) and +:error+ is the {Error}
    attr_reader :failures

    # @return [Array<String>] for {Table#upsert} only: ids of records that
    #   were newly created rather than updated
    attr_reader :created_record_ids

    def initialize
      @successes = []
      @failures = []
      @created_record_ids = []
    end

    # @api private
    def add_success(record)
      @successes << record
    end

    # @api private
    def add_failure(record_or_input, error)
      @failures << { record: record_or_input, error: error }
    end

    # @api private
    def add_created_ids(ids)
      @created_record_ids.concat(ids)
    end

    # @return [Boolean] true when no input failed
    def all_succeeded?
      @failures.empty?
    end
  end
end
