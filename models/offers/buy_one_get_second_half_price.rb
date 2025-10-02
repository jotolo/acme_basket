# frozen_string_literal: true

require 'bigdecimal'
require_relative 'offer'

module Offers
  class BuyOneGetSecondHalfPrice
    include Offer

    attr_reader :product

    def initialize(product:)
      @product = product
    end

    def calculate(quantity)
      # Use BigDecimal for precise calculation
      product_price = BigDecimal(product.price.to_s)
      total = BigDecimal('0')

      pairs = quantity / 2
      remainder = quantity % 2

      # Calculate cost for pairs (full price + half price)
      pairs.times do
        total += product_price
        total += (product_price / 2)
      end

      # Add any remaining single item at full price
      total += product_price * remainder

      total.round(2, :down) # Ensure consistent rounding
    end
  end
end
