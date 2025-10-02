# frozen_string_literal: true

require_relative 'models/basket'
require_relative 'models/product'
require_relative 'models/delivery_rule'
require_relative 'models/offers/buy_one_get_second_half_price'

# Test suite for Basket class
class BasketTest
  # Setup product catalog
  PRODUCT_CATALOG = [
    Product.new(code: 'R01', price: 32.95),
    Product.new(code: 'G01', price: 24.95),
    Product.new(code: 'B01', price: 7.95)
  ].freeze

  # Setup delivery rules (sorted by threshold descending)
  DELIVERY_RULES = [
    DeliveryRule.new(threshold: 90, cost: 0.0),
    DeliveryRule.new(threshold: 50, cost: 2.95),
    DeliveryRule.new(threshold: 0, cost: 4.95)
  ].freeze

  # Setup offers
  OFFERS = [
    Offers::BuyOneGetSecondHalfPrice.new(product: PRODUCT_CATALOG[0])
  ].freeze

  def self.run_tests
    puts "Running Basket Tests..."
    puts "=" * 50

    test_cases = [
      { products: ['B01', 'G01'], expected: 37.85 },
      { products: ['R01', 'R01'], expected: 54.37 },
      { products: ['R01', 'G01'], expected: 60.85 },
      { products: ['B01', 'B01', 'R01', 'R01', 'R01'], expected: 98.27 }
    ]

    passed = 0
    failed = 0

    test_cases.each_with_index do |test_case, index|
      basket = Basket.new(
        product_catalog: PRODUCT_CATALOG,
        delivery_rules: DELIVERY_RULES,
        offers: OFFERS
      )

      test_case[:products].each { |product| basket.add(product) }

      actual = basket.total
      expected = test_case[:expected]

      if actual == expected
        puts "✓ Test #{index + 1} PASSED: #{test_case[:products].join(', ')} = $#{actual}"
        passed += 1
      else
        puts "✗ Test #{index + 1} FAILED: #{test_case[:products].join(', ')}"
        puts "  Expected: $#{expected}"
        puts "  Got: $#{actual}"
        failed += 1
      end
    end

    puts "=" * 50
    puts "Results: #{passed} passed, #{failed} failed"
    puts "=" * 50

    failed.zero?
  end

  def self.run_exception_test
    puts "Running Exception Test..."
    puts "=" * 50

    basket = Basket.new(
      product_catalog: PRODUCT_CATALOG,
      delivery_rules: DELIVERY_RULES,
      offers: OFFERS
    )

    begin
      basket.add('invalid_product_code')
    rescue ArgumentError => e
      puts "✓ Exception Test PASSED: #{e.message}"
    else
      puts "✗ Exception Test FAILED: No exception raised"
    end

    puts "=" * 50
  end
end

# Run tests only if file is run directly
if __FILE__ == $PROGRAM_NAME
  success = BasketTest.run_tests
  BasketTest.run_exception_test

  exit(success ? 0 : 1)
end
