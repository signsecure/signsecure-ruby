# frozen_string_literal: true

require_relative "base_resource"
require_relative "../models/workflow"

module SignSecure
  module Resources
    # Reusable, versioned workflow definitions and launches.
    class Workflows < BaseResource
      def list
        body = @transport.request(:get, "/workflows")
        Array(body["items"]).map { |item| Models::WorkflowDefinition.from_hash(item) }
      end
      def create(body)
        @transport.request(:post, "/workflows", body: body)
      end
      def get(id)
        Models::WorkflowDefinition.from_hash(@transport.request(:get, "/workflows/#{encode_segment(id)}"))
      end
      def update(id, body)
        Models::WorkflowDefinition.from_hash(@transport.request(:patch, "/workflows/#{encode_segment(id)}", body: body))
      end
      def publish(id)
        Models::WorkflowVersion.from_hash(@transport.request(:post, "/workflows/#{encode_segment(id)}/publish"))
      end
      def run(id, body)
        Models::WorkflowRun.from_hash(@transport.request(:post, "/workflows/#{encode_segment(id)}/runs", body: body))
      end
    end
  end
end
