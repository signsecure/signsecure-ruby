# frozen_string_literal: true

# SignSecure — the official Ruby client library for the SignSecure e-signature
# REST API.
#
# Require +"signsecure"+ and construct a {SignSecure::Client} to get started.
# The SDK is built entirely on the Ruby standard library (net/http, json, uri)
# and has zero runtime gem dependencies.
#
# @example
#   require "signsecure"
#   client = SignSecure::Client.new(api_key: "signsecure_live_xxx")
#
# @see https://docs.signpad.signsecure.in
module SignSecure
end

require_relative "signsecure/version"
require_relative "signsecure/errors"
require_relative "signsecure/enums"

# Models
require_relative "signsecure/models/base"
require_relative "signsecure/models/page_info"
require_relative "signsecure/models/signature_placement"
require_relative "signsecure/models/workflow_config"
require_relative "signsecure/models/recipient_input"
require_relative "signsecure/models/field_config"
require_relative "signsecure/models/form_field"
require_relative "signsecure/models/presigned_post_upload"
require_relative "signsecure/models/recipient"
require_relative "signsecure/models/envelope"
require_relative "signsecure/models/requests"
require_relative "signsecure/models/signing"
require_relative "signsecure/models/template"
require_relative "signsecure/models/credit"
require_relative "signsecure/models/operations"
require_relative "signsecure/models/workflow"

# Core
require_relative "signsecure/page"
require_relative "signsecure/configuration"
require_relative "signsecure/transport"
require_relative "signsecure/uploader"
require_relative "signsecure/client"
