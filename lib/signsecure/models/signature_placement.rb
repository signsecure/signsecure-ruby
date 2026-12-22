# frozen_string_literal: true

require_relative "base"

module SignSecure
  module Models
    # A single coordinate position within a {CoordinatePlacement}.
    class Position
      # @return [Integer] 1-indexed page number.
      attr_reader :page_number
      # @return [Numeric] horizontal offset in PDF points from the left edge.
      attr_reader :x
      # @return [Numeric] vertical offset in PDF points from the top edge.
      attr_reader :y
      # @return [Numeric] signature width in PDF points.
      attr_reader :width
      # @return [Numeric] signature height in PDF points.
      attr_reader :height

      # @param page_number [Integer]
      # @param x [Numeric]
      # @param y [Numeric]
      # @param width [Numeric]
      # @param height [Numeric]
      def initialize(page_number:, x:, y:, width:, height:)
        @page_number = page_number
        @x           = x
        @y           = y
        @width       = width
        @height      = height
      end

      # @param hash [Hash, nil]
      # @return [Position, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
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
          "pageNumber" => page_number,
          "x"          => x,
          "y"          => y,
          "width"      => width,
          "height"     => height
        )
      end
    end

    # Text-based signature placement. The PDF is searched for +search_text+ and
    # the signature is placed relative to the match. Valid with +electronic+ and
    # +aadhaar_otp+ signature methods.
    class TextPlacement
      # @return ["text"] the discriminator.
      attr_reader :type
      # @return [String] the text string to search for inside the PDF.
      attr_reader :search_text
      # @return [Array<Integer>, nil] page numbers to search; omit / +[]+ / +[0]+
      #   means all pages.
      attr_reader :pages
      # @return [String, nil] +"above"+ or +"below"+; default +"below"+.
      attr_reader :position
      # @return [Numeric, nil] gap in PDF points between the text and signature.
      attr_reader :gap
      # @return [Numeric, nil] signature width in PDF points (default 200).
      attr_reader :width
      # @return [Numeric, nil] signature height in PDF points (default 50).
      attr_reader :height

      # @param search_text [String]
      # @param pages [Array<Integer>, nil]
      # @param position [String, nil]
      # @param gap [Numeric, nil]
      # @param width [Numeric, nil]
      # @param height [Numeric, nil]
      def initialize(search_text:, pages: nil, position: nil, gap: nil,
                     width: nil, height: nil)
        @type        = "text"
        @search_text = search_text
        @pages       = pages
        @position    = position
        @gap         = gap
        @width       = width
        @height      = height
      end

      # @param hash [Hash, nil]
      # @return [TextPlacement, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          search_text: f.call(hash, "searchText"),
          pages:       f.call(hash, "pages"),
          position:    f.call(hash, "position"),
          gap:         f.call(hash, "gap"),
          width:       f.call(hash, "width"),
          height:      f.call(hash, "height")
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "type"       => type,
          "searchText" => search_text,
          "pages"      => pages,
          "position"   => position,
          "gap"        => gap,
          "width"      => width,
          "height"     => height
        )
      end
    end

    # Coordinate-based signature placement. Places the signature at exact
    # positions on specific pages. Valid with all signature methods.
    class CoordinatePlacement
      # @return ["coordinates"] the discriminator.
      attr_reader :type
      # @return [Array<Position>] the coordinate positions.
      attr_reader :positions

      # @param positions [Array<Position>]
      def initialize(positions:)
        @type      = "coordinates"
        @positions = positions
      end

      # @param hash [Hash, nil]
      # @return [CoordinatePlacement, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(positions: Base.map_array(f.call(hash, "positions"), Position) || [])
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "type"      => type,
          "positions" => positions
        )
      end
    end

    # Discriminated-union factory for signature placements. Reads the +type+
    # discriminator and returns the matching {TextPlacement} or
    # {CoordinatePlacement}.
    module SignaturePlacement
      module_function

      # @param hash [Hash, nil] wire JSON with a +type+ discriminator.
      # @return [TextPlacement, CoordinatePlacement, nil]
      def from_hash(hash)
        return nil if hash.nil?

        type = Base.fetch(hash, "type")
        case type
        when "coordinates"
          CoordinatePlacement.from_hash(hash)
        else
          # Default to text placement (also covers "text").
          TextPlacement.from_hash(hash)
        end
      end
    end
  end
end
