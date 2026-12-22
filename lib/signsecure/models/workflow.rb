# frozen_string_literal: true

require_relative "base"

module SignSecure
  module Models
    # Forward-compatible value object for reusable workflow payloads.
    class WorkflowObject
      attr_reader :attributes
      def initialize(attributes = {}) = @attributes = attributes.transform_keys(&:to_s).freeze
      def self.from_hash(hash) = new(hash || {})
      def [](key) = attributes[key.to_s]
      def to_h = attributes
      def method_missing(name, *args)
        return attributes[name.to_s] if args.empty? && attributes.key?(name.to_s)
        super
      end
      def respond_to_missing?(name, include_private = false)
        attributes.key?(name.to_s) || super
      end
    end

    WorkflowDefinition = Class.new(WorkflowObject)
    WorkflowVersion = Class.new(WorkflowObject)
    WorkflowRun = Class.new(WorkflowObject)
  end
end
