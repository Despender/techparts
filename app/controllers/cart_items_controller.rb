# [ВЛАСНИЙ КОД] Додавання, зміна кількості та видалення позицій кошика (UC-03.2)
class CartItemsController < ApplicationController
  def create
    product = Product.published.find(params[:product_id])
    quantity = [params.fetch(:quantity, 1).to_i, 1].max
    item = current_cart.add_product(product, quantity)

    if item.errors.any?
      redirect_back_or_to cart_path, alert: item.errors.full_messages.to_sentence, status: :see_other
    else
      warnings = CompatibilityChecker.new(current_cart.cart_items.includes(product: :category).map(&:product)).warnings
      flash[:warning] = warnings.join(" ") if warnings.any?
      redirect_back_or_to cart_path, notice: "«#{product.name}» додано до кошика.", status: :see_other
    end
  end

  def update
    item = current_cart.cart_items.find(params[:id])
    quantity = params[:quantity].to_i
    if quantity <= 0
      item.destroy
      redirect_to cart_path, notice: "Позицію видалено з кошика.", status: :see_other
    elsif item.update(quantity: quantity)
      redirect_to cart_path, notice: "Кількість оновлено.", status: :see_other
    else
      redirect_to cart_path, alert: item.errors.full_messages.to_sentence, status: :see_other
    end
  end

  def destroy
    current_cart.cart_items.find(params[:id]).destroy
    redirect_to cart_path, notice: "Позицію видалено з кошика.", status: :see_other
  end
end
