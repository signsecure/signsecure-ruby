# frozen_string_literal: true

require_relative "base"
require_relative "field_config"

module SignSecure
  module Models
    # An interactive form field to place on an envelope (request model).
    class FormFieldInput
      # @return [String] {Enums::FieldType}.
      attr_reader :type
      # @return [String] unique key for the field within the envelope.
      attr_reader :field_key
      # @return [Integer] 1-indexed page number.
      attr_reader :page_number
      # @return [Numeric] horizontal offset in PDF points from the left edge.
      attr_reader :x
      # @return [Numeric] vertical offset in PDF points from the top edge.
      attr_reader :y
      # @return [Numeric] field width in PDF points.
      attr_reader :width
      # @return [Numeric] field height in PDF points.
      attr_reader :height
      # @return [String, nil] field label.
      attr_reader :label
      # @return [Boolean, nil] whether the field is required (default false).
      attr_reader :required
      # @return [String, nil] placeholder text.
      attr_reader :placeholder
      # @return [String, nil] id of the recipient this field is assigned to.
      attr_reader :recipient_id
      # @return [Object, nil] pre-filled value (string, number, or boolean).
      attr_reader :default_value
      # @return [Boolean, nil] render as multi-line (text/textarea).
      attr_reader :multiline
      # @return [Boolean, nil] render the label next to a checkbox.
      attr_reader :show_label
      # @return [Array<String>, nil] choices for dropdown fields.
      attr_reader :options
      # @return [RadioGroupConfig, nil] configuration for radio fields.
      attr_reader :radio_group
      # @return [FieldValidationRules, nil] validation rules.
      attr_reader :validation
      # @return [Boolean, nil] whether the field is read-only (default false).
      attr_reader :read_only
      # @return [String, nil] {Enums::FontFamily}.
      attr_reader :font_family
      # @return [String, nil] {Enums::FontWeight}.
      attr_reader :font_weight
      # @return [String, nil] {Enums::FontStyle}.
      attr_reader :font_style
      # @return [Numeric, nil] font size in points (6–72).
      attr_reader :font_size
      # @return [String, nil] text color as a hex string (e.g. +#1a1a1a+).
      attr_reader :text_color
      # @return [Numeric, nil] checkbox glyph size in PDF points.
      attr_reader :checkbox_size
      # @return [Numeric, nil] checkbox label font size (8–24).
      attr_reader :checkbox_label_font_size

      # rubocop:disable Metrics/ParameterLists

      # @param type [String]
      # @param field_key [String]
      # @param page_number [Integer]
      # @param x [Numeric]
      # @param y [Numeric]
      # @param width [Numeric]
      # @param height [Numeric]
      # @param label [String, nil]
      # @param required [Boolean, nil]
      # @param placeholder [String, nil]
      # @param recipient_id [String, nil]
      # @param default_value [Object, nil]
      # @param multiline [Boolean, nil]
      # @param show_label [Boolean, nil]
      # @param options [Array<String>, nil]
      # @param radio_group [RadioGroupConfig, nil]
      # @param validation [FieldValidationRules, nil]
      # @param read_only [Boolean, nil]
      # @param font_family [String, nil]
      # @param font_weight [String, nil]
      # @param font_style [String, nil]
      # @param font_size [Numeric, nil]
      # @param text_color [String, nil]
      # @param checkbox_size [Numeric, nil]
      # @param checkbox_label_font_size [Numeric, nil]
      def initialize(type:, field_key:, page_number:, x:, y:, width:, height:,
                     label: nil, required: nil, placeholder: nil, recipient_id: nil,
                     default_value: nil, multiline: nil, show_label: nil, options: nil,
                     radio_group: nil, validation: nil, read_only: nil,
                     font_family: nil, font_weight: nil, font_style: nil,
                     font_size: nil, text_color: nil, checkbox_size: nil,
                     checkbox_label_font_size: nil)
        @type                     = type
        @field_key                = field_key
        @page_number              = page_number
        @x                        = x
        @y                        = y
        @width                    = width
        @height                   = height
        @label                    = label
        @required                 = required
        @placeholder              = placeholder
        @recipient_id             = recipient_id
        @default_value            = default_value
        @multiline                = multiline
        @show_label               = show_label
        @options                  = options
        @radio_group              = radio_group
        @validation               = validation
        @read_only                = read_only
        @font_family              = font_family
        @font_weight              = font_weight
        @font_style               = font_style
        @font_size                = font_size
        @text_color               = text_color
        @checkbox_size            = checkbox_size
        @checkbox_label_font_size = checkbox_label_font_size
      end
      # rubocop:enable Metrics/ParameterLists

      # @param hash [Hash, nil]
      # @return [FormFieldInput, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          type:                     f.call(hash, "type"),
          field_key:                f.call(hash, "fieldKey"),
          page_number:              f.call(hash, "pageNumber"),
          x:                        f.call(hash, "x"),
          y:                        f.call(hash, "y"),
          width:                    f.call(hash, "width"),
          height:                   f.call(hash, "height"),
          label:                    f.call(hash, "label"),
          required:                 f.call(hash, "required"),
          placeholder:              f.call(hash, "placeholder"),
          recipient_id:             f.call(hash, "recipientId"),
          default_value:            f.call(hash, "defaultValue"),
          multiline:                f.call(hash, "multiline"),
          show_label:               f.call(hash, "showLabel"),
          options:                  f.call(hash, "options"),
          radio_group:              RadioGroupConfig.from_hash(f.call(hash, "radioGroup")),
          validation:               FieldValidationRules.from_hash(f.call(hash, "validation")),
          read_only:                f.call(hash, "readOnly"),
          font_family:              f.call(hash, "fontFamily"),
          font_weight:              f.call(hash, "fontWeight"),
          font_style:               f.call(hash, "fontStyle"),
          font_size:                f.call(hash, "fontSize"),
          text_color:               f.call(hash, "textColor"),
          checkbox_size:            f.call(hash, "checkboxSize"),
          checkbox_label_font_size: f.call(hash, "checkboxLabelFontSize")
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "type"                  => type,
          "fieldKey"              => field_key,
          "pageNumber"            => page_number,
          "x"                     => x,
          "y"                     => y,
          "width"                 => width,
          "height"                => height,
          "label"                 => label,
          "required"              => required,
          "placeholder"           => placeholder,
          "recipientId"           => recipient_id,
          "defaultValue"          => default_value,
          "multiline"             => multiline,
          "showLabel"             => show_label,
          "options"               => options,
          "radioGroup"            => radio_group,
          "validation"            => validation,
          "readOnly"              => read_only,
          "fontFamily"            => font_family,
          "fontWeight"            => font_weight,
          "fontStyle"             => font_style,
          "fontSize"              => font_size,
          "textColor"             => text_color,
          "checkboxSize"          => checkbox_size,
          "checkboxLabelFontSize" => checkbox_label_font_size
        )
      end
    end

    # A form field returned by the API (response model). Same shape as
    # {FormFieldInput} plus a server-assigned +id+.
    class FormField
      # @return [String] server-assigned field id.
      attr_reader :id
      # @return [String] {Enums::FieldType}.
      attr_reader :type
      # @return [String] unique key for the field within the envelope.
      attr_reader :field_key
      # @return [Integer] 1-indexed page number.
      attr_reader :page_number
      # @return [Numeric] horizontal offset in PDF points.
      attr_reader :x
      # @return [Numeric] vertical offset in PDF points.
      attr_reader :y
      # @return [Numeric] field width in PDF points.
      attr_reader :width
      # @return [Numeric] field height in PDF points.
      attr_reader :height
      # @return [String, nil] field label.
      attr_reader :label
      # @return [Boolean, nil] whether the field is required.
      attr_reader :required
      # @return [Boolean, nil] whether the field is read-only.
      attr_reader :read_only
      # @return [String, nil] id of the recipient this field is assigned to.
      attr_reader :recipient_id
      # @return [Object, nil] pre-filled value.
      attr_reader :default_value
      # @return [String, nil] placeholder text.
      attr_reader :placeholder
      # @return [Array<String>, nil] dropdown choices.
      attr_reader :options
      # @return [FieldValidationRules, nil] validation rules.
      attr_reader :validation
      # @return [Boolean, nil] multi-line rendering flag.
      attr_reader :multiline
      # @return [Boolean, nil] whether the checkbox label is rendered.
      attr_reader :show_label
      # @return [String, nil] {Enums::FontFamily}.
      attr_reader :font_family
      # @return [String, nil] {Enums::FontWeight}.
      attr_reader :font_weight
      # @return [String, nil] {Enums::FontStyle}.
      attr_reader :font_style
      # @return [Numeric, nil] font size in points.
      attr_reader :font_size
      # @return [String, nil] text color hex string.
      attr_reader :text_color
      # @return [Numeric, nil] checkbox glyph size.
      attr_reader :checkbox_size
      # @return [Numeric, nil] checkbox label font size.
      attr_reader :checkbox_label_font_size
      # @return [RadioGroupConfig, nil] radio configuration.
      attr_reader :radio_group

      # rubocop:disable Metrics/ParameterLists

      # @see FormFieldInput#initialize
      # @param id [String]
      def initialize(id:, type: nil, field_key: nil, page_number: nil, x: nil,
                     y: nil, width: nil, height: nil, label: nil, required: nil,
                     read_only: nil, recipient_id: nil, default_value: nil,
                     placeholder: nil, options: nil, validation: nil, multiline: nil,
                     show_label: nil, font_family: nil, font_weight: nil,
                     font_style: nil, font_size: nil, text_color: nil,
                     checkbox_size: nil, checkbox_label_font_size: nil, radio_group: nil)
        @id                       = id
        @type                     = type
        @field_key                = field_key
        @page_number              = page_number
        @x                        = x
        @y                        = y
        @width                    = width
        @height                   = height
        @label                    = label
        @required                 = required
        @read_only                = read_only
        @recipient_id             = recipient_id
        @default_value            = default_value
        @placeholder              = placeholder
        @options                  = options
        @validation               = validation
        @multiline                = multiline
        @show_label               = show_label
        @font_family              = font_family
        @font_weight              = font_weight
        @font_style               = font_style
        @font_size                = font_size
        @text_color               = text_color
        @checkbox_size            = checkbox_size
        @checkbox_label_font_size = checkbox_label_font_size
        @radio_group              = radio_group
      end
      # rubocop:enable Metrics/ParameterLists

      # @param hash [Hash, nil]
      # @return [FormField, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          id:                       f.call(hash, "id"),
          type:                     f.call(hash, "type"),
          field_key:                f.call(hash, "fieldKey"),
          page_number:              f.call(hash, "pageNumber"),
          x:                        f.call(hash, "x"),
          y:                        f.call(hash, "y"),
          width:                    f.call(hash, "width"),
          height:                   f.call(hash, "height"),
          label:                    f.call(hash, "label"),
          required:                 f.call(hash, "required"),
          read_only:                f.call(hash, "readOnly"),
          recipient_id:             f.call(hash, "recipientId"),
          default_value:            f.call(hash, "defaultValue"),
          placeholder:              f.call(hash, "placeholder"),
          options:                  f.call(hash, "options"),
          validation:               FieldValidationRules.from_hash(f.call(hash, "validation")),
          multiline:                f.call(hash, "multiline"),
          show_label:               f.call(hash, "showLabel"),
          font_family:              f.call(hash, "fontFamily"),
          font_weight:              f.call(hash, "fontWeight"),
          font_style:               f.call(hash, "fontStyle"),
          font_size:                f.call(hash, "fontSize"),
          text_color:               f.call(hash, "textColor"),
          checkbox_size:            f.call(hash, "checkboxSize"),
          checkbox_label_font_size: f.call(hash, "checkboxLabelFontSize"),
          radio_group:              RadioGroupConfig.from_hash(f.call(hash, "radioGroup"))
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "id"                    => id,
          "type"                  => type,
          "fieldKey"              => field_key,
          "pageNumber"            => page_number,
          "x"                     => x,
          "y"                     => y,
          "width"                 => width,
          "height"                => height,
          "label"                 => label,
          "required"              => required,
          "readOnly"              => read_only,
          "recipientId"           => recipient_id,
          "defaultValue"          => default_value,
          "placeholder"           => placeholder,
          "options"               => options,
          "validation"            => validation,
          "multiline"             => multiline,
          "showLabel"             => show_label,
          "fontFamily"            => font_family,
          "fontWeight"            => font_weight,
          "fontStyle"             => font_style,
          "fontSize"              => font_size,
          "textColor"             => text_color,
          "checkboxSize"          => checkbox_size,
          "checkboxLabelFontSize" => checkbox_label_font_size,
          "radioGroup"            => radio_group
        )
      end
    end

    # A filled form-field value returned by +formFields.getValues+.
    class FilledValue
      # @return [String, nil] value record id.
      attr_reader :id
      # @return [String, nil] the form-field id this value belongs to.
      attr_reader :field_id
      # @return [String, nil] the recipient who filled it.
      attr_reader :recipient_id
      # @return [Object, nil] the filled value (untyped — string/number/boolean).
      attr_reader :value
      # @return [String, nil] ISO-8601 timestamp when filled.
      attr_reader :filled_at

      # @param id [String, nil]
      # @param field_id [String, nil]
      # @param recipient_id [String, nil]
      # @param value [Object, nil]
      # @param filled_at [String, nil]
      def initialize(id: nil, field_id: nil, recipient_id: nil, value: nil, filled_at: nil)
        @id           = id
        @field_id     = field_id
        @recipient_id = recipient_id
        @value        = value
        @filled_at    = filled_at
      end

      # @param hash [Hash, nil]
      # @return [FilledValue, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          id:           f.call(hash, "id"),
          field_id:     f.call(hash, "fieldId"),
          recipient_id: f.call(hash, "recipientId"),
          value:        f.call(hash, "value"),
          filled_at:    f.call(hash, "filledAt")
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "id"          => id,
          "fieldId"     => field_id,
          "recipientId" => recipient_id,
          "value"       => value,
          "filledAt"    => filled_at
        )
      end
    end
  end
end
