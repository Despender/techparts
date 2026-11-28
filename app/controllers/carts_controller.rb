# [ВЛАСНИЙ КОД] Перегляд кошика + попередження про несумісність (UC-03.2, UC-04.3)
class CartsController < ApplicationController
  def show
    @cart = current_cart
    @items = @cart.cart_items.includes(product: :category).order(:id)
    @warnings = CompatibilityChecker.new(@items.map(&:product)).warnings
  end
end
