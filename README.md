# Acme Widget Co - Sales System Basket

A Ruby implementation of a shopping basket system for Acme Widget Co that handles product pricing, special offers, and delivery charge calculations.

## Features

- **Product Catalog Management**: Support for multiple products with individual pricing
- **Dynamic Delivery Charges**: Tiered delivery costs based on order subtotal
- **Special Offers**: Flexible offer system (currently supports "buy one get second half price")
- **Precise Decimal Arithmetic**: Uses BigDecimal to ensure accurate monetary calculations

## Product Catalog

| Product      | Code | Price  |
| ------------ | ---- | ------ |
| Red Widget   | R01  | $32.95 |
| Green Widget | G01  | $24.95 |
| Blue Widget  | B01  | $7.95  |

## Delivery Charges

| Order Subtotal | Delivery Cost |
| -------------- | ------------- |
| Under $50      | $4.95         |
| $50 - $89.99   | $2.95         |
| $90 or more    | FREE          |

## Special Offers

- **Red Widget Offer**: Buy one red widget (R01), get the second half price

## Installation

No external dependencies required. This solution uses only Ruby standard library.

**Requirements**: Ruby 3.3 or higher

## Usage

### Basic Example

```ruby
require_relative 'models/basket'
require_relative 'models/product'
require_relative 'models/delivery_rule'
require_relative 'models/offers/buy_one_get_second_half_price'

# Define product catalog
product_catalog = [
  Product.new('R01', 32.95),
  Product.new('G01', 24.95),
  Product.new('B01', 7.95)
]

# Define delivery rules
delivery_rules = [
  DeliveryRule.new(threshold: 90, cost: 0.0),
  DeliveryRule.new(threshold: 50, cost: 2.95),
  DeliveryRule.new(threshold: 0, cost: 4.95)
]

# Define offers
offers = [
  Offers::BuyOneGetSecondHalfPrice.new(product: product_catalog[0])
]

# Create a new basket
basket = Basket.new(
  product_catalog: product_catalog,
  delivery_rules: delivery_rules,
  offers: offers
)

# Add products
basket.add('B01')
basket.add('G01')

# Get total
puts basket.total  # => 37.85
```

### Running Tests

The repository includes a comprehensive test suite that validates all example baskets:

```bash
ruby test_basket.rb
```

Expected output:

```
Running Basket Tests...
==================================================
✓ Test 1 PASSED: B01, G01 = $37.85
✓ Test 2 PASSED: R01, R01 = $54.37
✓ Test 3 PASSED: R01, G01 = $60.85
✓ Test 4 PASSED: B01, B01, R01, R01, R01 = $98.27
==================================================
Results: 4 passed, 0 failed
==================================================
Running Exception Test...
==================================================
✓ Exception Test PASSED: Product code 'invalid_product_code' not found in catalog
==================================================
```

## API Reference

### `Basket.new(product_catalog:, delivery_rules:, offers: [])`

Initialize a new basket instance.

**Parameters:**

- `product_catalog` (Array[Product]): Array of products
- `delivery_rules` (Array[DeliveryRule]): Array of delivery rules sorted by threshold descending
- `offers` (Array[Offer]): Optional array of offer configurations

### `basket.add(product_code)`

Add a product to the basket.

**Parameters:**

- `product_code` (String): The product code to add

**Raises:**

- `ArgumentError` if product code is not in the catalog

### `basket.total`

Calculate and return the total cost of the basket.

**Returns:**

- (Float): Total cost including offers and delivery, rounded to 2 decimal places

## Implementation Details

### Pricing Calculation Order

1. **Group items**: Products are grouped by code and counted
2. **Apply offers**: Special offers are applied to eligible products
3. **Calculate subtotal**: Individual line totals are summed
4. **Determine delivery**: Delivery costs are calculated based on subtotal
5. **Calculate total**: Subtotal + delivery costs

### Rounding Strategy

The implementation uses **BigDecimal** with **downward rounding** (`:down`) for half-price calculations to ensure precise monetary arithmetic. This approach:

- Prevents floating-point precision errors
- Rounds amounts down to 2 decimal places (e.g., $16.475 → $16.47)
- Ensures consistent and predictable results

### Offer Implementation

The "buy one get second half price" offer works as follows:

- Products are paired: every 2 items form a pair
- Each pair costs: full price + half price
- Any remaining single item is charged at full price
- Total is rounded down to 2 decimal places

**Example**: 3 Red Widgets (R01) at $32.95 each

- Pair 1: $32.95 + $16.47 = $49.42
- Remaining (1): $32.95
- Total: $82.37

## Assumptions

1. **Product codes are case-sensitive**: 'R01' is different from 'r01'
2. **Delivery rules are inclusive**: A subtotal of exactly $50.00 qualifies for the $2.95 delivery tier
3. **Offers apply automatically**: Offers apply if conditions are met
4. **Single offer per product**: Each product can have at most one active offer
5. **Rounding occurs at line level**: Each product line is rounded before summing
6. **Delivery calculation**: Delivery cost is calculated on the subtotal after offers are applied
7. **Order of operations**: Offers are applied before delivery charges
8. **Invalid product codes**: Adding a non-existent product code raises an error
9. **Extensibility**: The offer system is designed to be extensible for future offer types

## Test Cases

All provided test cases pass:

| Products                | Breakdown                                | Total  |
| ----------------------- | ---------------------------------------- | ------ |
| B01, G01                | $7.95 + $24.95 + $4.95 delivery          | $37.85 |
| R01, R01                | $32.95 + $16.47 (offer) + $4.95 delivery | $54.37 |
| R01, G01                | $32.95 + $24.95 + $2.95 delivery         | $60.85 |
| B01, B01, R01, R01, R01 | $15.90 + $82.37 (offer) + $0 delivery    | $98.27 |
