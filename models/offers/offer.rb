# frozen_string_literal: true

module Offers
  module Offer
    def calculate(quantity)
      raise NotImplementedError, "#{self.class} must implement the calculate method"
    end

    def product
      raise NotImplementedError, "#{self.class} must implement the product method"
    end
  end
end
