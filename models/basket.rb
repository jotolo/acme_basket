# frozen_string_literal: true

require 'bigdecimal'

class Basket
  attr_reader :items, :product_catalog, :delivery_rules, :offers

  def initialize(product_catalog:, delivery_rules:, offers: [])
    @product_catalog = product_catalog || []
    @delivery_rules = delivery_rules&.sort_by { |rule| -rule.threshold } || []
    @offers = offers || []
    @items = []
  end

  def add(product_code)
    unless product_catalog.any? { |product| product.code == product_code }
      raise ArgumentError, "Product code '#{product_code}' not found in catalog"
    end

    @items << product_code
  end

  def total
    subtotal = calculate_subtotal
    delivery_costs = calculate_delivery_costs(subtotal)
    (subtotal + delivery_costs).to_f.round(2)
  end

  private

  def calculate_subtotal
    item_counts = items.group_by(&:itself).transform_values(&:count)

    total = BigDecimal('0')

    item_counts.each do |product_code, quantity|
      offer = offers.find { |o| o.product.code == product_code }

      if offer
        line_total = offer.calculate(quantity)
        total += line_total.round(2, :down)
      else
        product = product_catalog.find { |product| product.code == product_code }
        product_price = BigDecimal(product.price.to_s)
        line_total = product_price * quantity
        total += line_total.round(2, :down)
      end
    end

    total
  end

  def calculate_delivery_costs(subtotal)
    rule = delivery_rules.find { |r| subtotal >= r.threshold }
    rule ? rule.cost : BigDecimal('0')
  end
end
