class AirtableClient

  # A single Airtable record: a set of fields plus (once persisted) an id.
  #
  # Attributes are readable by original column name, underscored symbol, or
  # generated accessor method:
  #
  #   record = AirtableClient::Record.new('Full Name' => 'Sarah Jaine')
  #   record['Full Name']  # => "Sarah Jaine"
  #   record[:full_name]   # => "Sarah Jaine"
  #   record.full_name     # => "Sarah Jaine"
  #
  # Writing back to the API uses {#fields}, which preserves the original
  # column-name capitalisation.
  class Record
    # @param attrs [Hash] field name => value; include +id+ for an
    #   already-persisted record
    def initialize(attrs={})
      override_attributes!(attrs)
    end

    # @return [String, nil] the record id, nil until persisted
    def id; @attrs[:id]; end

    # @param val [String] the record id
    def id=(val); @attrs[:id] = val; end

    # Reads an attribute by column name or underscored symbol.
    #
    # @param name [String, Symbol]
    # @return [Object] the value, or +""+ when the attribute is absent
    def [](name)
      @attrs.has_key?(to_key(name)) ? @attrs[to_key(name)] : ""
    end

    # Sets an attribute, defining an accessor method for it when possible.
    #
    # @param name [String, Symbol]
    # @param value [Object]
    def []=(name, value)
      @column_keys << name
      @attrs[to_key(name)] = value
      define_accessor(name) unless respond_to?(name)
    end

    def inspect
      "#<AirtableClient::Record #{attributes.map { |a, v| ":#{a}=>#{v.inspect}" }.join(", ")}>"
    end

    # @return [Hash{Symbol => Object}] attributes keyed by underscored symbol
    def attributes; @attrs; end

    # Replaces all attributes. Called by {Table#create} and {Table#update}
    # with the API response.
    #
    # @param attrs [Hash] field name => value
    def override_attributes!(attrs={})
      @column_keys = attrs.keys
      @attrs = attrs.to_h { |k, v| [to_key(k), v] }
      @attrs.each_key { |k| define_accessor(k) }
    end

    # @return [Hash] attributes keyed by the original column names, as sent
    #   in API request bodies
    def fields
      @column_keys.to_h { |k| [k, @attrs[to_key(k)]] }
    end

    # {#fields} without the id in any spelling — Airtable rejects an +id+
    # inside a request body.
    #
    # @return [Hash] attributes safe to send in an update request
    def fields_for_update
      fields.reject { |k, _| to_key(k) == :id }
    end

    def method_missing(name, *args, &blk)
      # Accessor for attributes
      if args.empty? && blk.nil? && @attrs.has_key?(name)
        @attrs[name]
      else
        super
      end
    end

    def respond_to?(name, include_private = false)
      @attrs.has_key?(name) || super
    end

    protected

    def to_key(string)
      string.is_a?(Symbol) ? string : underscore(string).to_sym
    end

    def underscore(string)
      string.gsub(/::/, '/').
        gsub(/([A-Z]+)([A-Z][a-z])/,'\1_\2').
        gsub(/([a-z\d])([A-Z])/,'\1_\2').
        gsub(/\s/, '_').tr("-", "_").downcase
    end

    def define_accessor(name)
      return if self.class.method_defined?(name)

      self.class.send(:define_method, name) { @attrs[name] }
    end

  end # Record
end # Airtable
