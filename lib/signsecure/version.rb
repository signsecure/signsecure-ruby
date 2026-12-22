# frozen_string_literal: true

module SignSecure
  # The semantic version of the SignSecure Ruby SDK.
  #
  # This value is public API: it is embedded in the +User-Agent+ header sent on
  # every request (+signsecure-ruby/<VERSION>+) and may be read by callers.
  VERSION = "1.1.0"
end
