# frozen_string_literal: true

module SignSecure
  module Models
    # Shared helpers for typed model classes.
    #
    # Every model in {SignSecure::Models} is an immutable value object built from
    # the wire JSON via a +from_hash+ factory and serialized back via +to_h+.
    # This module provides small conversion utilities used by those factories.
    module Base
      module_function

      # Fetch a key from a wire hash, tolerating symbol or string keys.
      #
      # @param hash [Hash, nil]
      # @param key [String] the JSON (camelCase) key.
      # @return [Object, nil]
      def fetch(hash, key)
        return nil if hash.nil?

        if hash.key?(key)
          hash[key]
        else
          hash[key.to_sym]
        end
      end

      # Map an array of wire hashes to model instances.
      #
      # @param value [Array, nil]
      # @param klass [Class] a model class responding to +from_hash+.
      # @return [Array, nil]
      def map_array(value, klass)
        return nil if value.nil?

        Array(value).map { |item| klass.from_hash(item) }
      end

      # Build a single model instance from a wire hash (nil-safe).
      #
      # @param value [Hash, nil]
      # @param klass [Class]
      # @return [Object, nil]
      def build(value, klass)
        return nil if value.nil?

        klass.from_hash(value)
      end

      # Serialize a value that may be a model, an array of models, or a plain
      # scalar, into JSON-ready data. Drops +nil+s from arrays' element output
      # only where the element itself is nil.
      #
      # @param value [Object, nil]
      # @return [Object, nil]
      def dump(value)
        case value
        when nil
          nil
        when Array
          value.map { |v| dump(v) }
        else
          value.respond_to?(:to_h) && !value.is_a?(Hash) ? value.to_h : value
        end
      end

      # Build a compact hash, omitting keys whose value is +nil+. Model/array
      # values are serialized via {dump}.
      #
      # @param pairs [Hash{String => Object}]
      # @return [Hash{String => Object}]
      def compact(pairs)
        result = {}
        pairs.each do |key, value|
          next if value.nil?

          result[key] = dump(value)
        end
        result
      end
    end
  end
end
