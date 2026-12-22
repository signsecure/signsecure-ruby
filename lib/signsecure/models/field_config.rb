# frozen_string_literal: true

require_relative "base"

module SignSecure
  module Models
    # Optional validation rules applied when a recipient fills a form field.
    class FieldValidationRules
      # @return [Numeric, nil] minimum numeric value (number fields).
      attr_reader :min
      # @return [Numeric, nil] maximum numeric value (number fields).
      attr_reader :max
      # @return [String, nil] regular expression the value must match.
      attr_reader :pattern
      # @return [Integer, nil] minimum text length.
      attr_reader :min_length
      # @return [Integer, nil] maximum text length (also enforced by the PDF engine).
      attr_reader :max_length

      # @param min [Numeric, nil]
      # @param max [Numeric, nil]
      # @param pattern [String, nil]
      # @param min_length [Integer, nil]
      # @param max_length [Integer, nil]
      def initialize(min: nil, max: nil, pattern: nil, min_length: nil, max_length: nil)
        @min        = min
        @max        = max
        @pattern    = pattern
        @min_length = min_length
        @max_length = max_length
      end

      # @param hash [Hash, nil]
      # @return [FieldValidationRules, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          min:        f.call(hash, "min"),
          max:        f.call(hash, "max"),
          pattern:    f.call(hash, "pattern"),
          min_length: f.call(hash, "minLength"),
          max_length: f.call(hash, "maxLength")
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "min"       => min,
          "max"       => max,
          "pattern"   => pattern,
          "minLength" => min_length,
          "maxLength" => max_length
        )
      end
    end

    # A single option within a {RadioGroupConfig}.
    class RadioOption
      # @return [String] the stored value when selected.
      attr_reader :value
      # @return [String, nil] label rendered next to the radio (defaults to value).
      attr_reader :label
      # @return [Integer, nil] page number (MANUAL layout only).
      attr_reader :page_number
      # @return [Numeric, nil] horizontal position (MANUAL layout only).
      attr_reader :x
      # @return [Numeric, nil] vertical position (MANUAL layout only).
      attr_reader :y
      # @return [Numeric, nil] option width (MANUAL layout only).
      attr_reader :width
      # @return [Numeric, nil] option height (MANUAL layout only).
      attr_reader :height

      # @param value [String]
      # @param label [String, nil]
      # @param page_number [Integer, nil]
      # @param x [Numeric, nil]
      # @param y [Numeric, nil]
      # @param width [Numeric, nil]
      # @param height [Numeric, nil]
      def initialize(value:, label: nil, page_number: nil, x: nil, y: nil,
                     width: nil, height: nil)
        @value       = value
        @label       = label
        @page_number = page_number
        @x           = x
        @y           = y
        @width       = width
        @height      = height
      end

      # @param hash [Hash, nil]
      # @return [RadioOption, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          value:       f.call(hash, "value"),
          label:       f.call(hash, "label"),
          page_number: f.call(hash, "pageNumber"),
          x:           f.call(hash, "x"),
          y:           f.call(hash, "y"),
          width:       f.call(hash, "width"),
          height:      f.call(hash, "height")
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "value"      => value,
          "label"      => label,
          "pageNumber" => page_number,
          "x"          => x,
          "y"          => y,
          "width"      => width,
          "height"     => height
        )
      end
    end

    # Configuration for +radio+ form fields.
    class RadioGroupConfig
      # @return [Array<RadioOption>] the radio options.
      attr_reader :options
      # @return [String, nil] {Enums::RadioLayout} — +AUTO+ (default) or +MANUAL+.
      attr_reader :layout
      # @return [String, nil] {Enums::RadioDirection} (AUTO layout only).
      attr_reader :direction
      # @return [Numeric, nil] origin-to-origin stride between options (points).
      attr_reader :spacing
      # @return [Numeric, nil] radio button diameter (points).
      attr_reader :radio_size
      # @return [Numeric, nil] label font size.
      attr_reader :label_font_size

      # @param options [Array<RadioOption>]
      # @param layout [String, nil]
      # @param direction [String, nil]
      # @param spacing [Numeric, nil]
      # @param radio_size [Numeric, nil]
      # @param label_font_size [Numeric, nil]
      def initialize(options:, layout: nil, direction: nil, spacing: nil,
                     radio_size: nil, label_font_size: nil)
        @options         = options
        @layout          = layout
        @direction       = direction
        @spacing         = spacing
        @radio_size      = radio_size
        @label_font_size = label_font_size
      end

      # @param hash [Hash, nil]
      # @return [RadioGroupConfig, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          options:         Base.map_array(f.call(hash, "options"), RadioOption) || [],
          layout:          f.call(hash, "layout"),
          direction:       f.call(hash, "direction"),
          spacing:         f.call(hash, "spacing"),
          radio_size:      f.call(hash, "radioSize"),
          label_font_size: f.call(hash, "labelFontSize")
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "options"       => options,
          "layout"        => layout,
          "direction"     => direction,
          "spacing"       => spacing,
          "radioSize"     => radio_size,
          "labelFontSize" => label_font_size
        )
      end
    end
  end
end
