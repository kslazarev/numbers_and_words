# frozen_string_literal: true

module NumbersAndWords
  module Wrappers
    class Float
      ZERO_SYMBOL = '0'

      attr_accessor :number

      def initialize(number)
        @number = number
      end

      def to_words(options = {})
        Sign.words(rounded(options[:precision]), options) { |value| unsigned_words(value, options) }
      end

      # A precision shorter than the fractional part rounds the number to that many places (0.129 with precision: 2
      # reads 0.13).
      def rounded(precision)
        precision ? number.round(precision).to_f : number
      end

      private

      def unsigned_words(value, options)
        @options = options
        @parts = decimal_string(value).split('.')
        words = []
        words << integral_part_with(options)
        words << fractional_part_with(options) unless fractional_part_is_nil?
        NumbersAndWords::WordsArray.new(words).join options
      end

      attr_accessor :options

      attr_reader :parts

      def decimal_string(value)
        text = value.to_s
        return text unless text.include?('e')

        mantissa, exponent = text.split('e')
        integral, fraction = mantissa.split('.')
        digits = (integral + fraction).sub(/0+\z/, '')
        place_decimal_point(digits, integral.length + exponent.to_i)
      end

      def place_decimal_point(digits, position)
        return "0.#{ZERO_SYMBOL * -position}#{digits}" if position <= 0

        digits.ljust(position + 1, ZERO_SYMBOL).insert(position, '.')
      end

      def integral_part
        parts.first
      end

      def fractional_part
        part = parts.last
        part = part.ljust(precision, ZERO_SYMBOL) if precision
        part
      end

      def integral_part_with(options)
        # Internal options (integral, fractional) bypass the public option validation.
        Wrappers::Integer.new(integral_part.to_i).to_words options.merge(integral_options)
      end

      def fractional_part_with(options)
        Wrappers::Integer.new(fractional_part.to_i).to_words options.merge(fractional_options)
      end

      # with_fraction: tells the integral part whether a fractional part follows it.
      def integral_options
        { integral: { with_fraction: !fractional_part_is_nil? } }
      end

      def fractional_options
        length = precision || fractional_part.length
        { fractional: { length: } }
      end

      def fractional_part_is_nil?
        fractional_part.to_i.zero?
      end

      def precision
        options.fetch(:precision, nil)
      end
    end
  end
end
