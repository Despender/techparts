# [ГЕНЕРОВАНО] test/test_helper.rb (rails new); [ВЛАСНЕ] — допоміжні методи створення тестових даних
ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

# Допоміжні методи замість фікстур: кожен тест створює лише ті записи, які йому потрібні
module TestData
  PASSWORD = "Password123".freeze

  def create_user(role: :customer, email: nil)
    User.create!(name: "Тестовий користувач", email: email || "user#{SecureRandom.hex(4)}@example.com",
                 phone: "+380501234567", password: PASSWORD, password_confirmation: PASSWORD, role: role)
  end

  def create_category(slug: nil, name: "Категорія", parent: nil)
    Category.create!(name: name, slug: slug || "cat-#{SecureRandom.hex(3)}", parent: parent)
  end

  def create_product(category: nil, price: 1000, stock: 10, specs: {}, name: "Тестовий товар")
    Product.create!(category: category || create_category, sku: "SKU-#{SecureRandom.hex(4).upcase}",
                    name: name, brand: "Brand", price: price, stock: stock, specs: specs)
  end

  def order_params(delivery: "nova_poshta", payment: "card")
    { recipient_name: "Іван Петренко", phone: "+380501234567", delivery_type: delivery,
      city: "Київ", address: "Відділення №12", payment_method: payment }
  end

  def place_order(user, products, delivery: "nova_poshta", payment: "card")
    cart = user.cart || user.create_cart!
    Array(products).each { |product| cart.add_product(product, 1) }
    PlaceOrder.new(user: user, cart: cart, params: order_params(delivery: delivery, payment: payment)).call
  end
end

module ActiveSupport
  class TestCase
    include TestData
  end
end

module ActionDispatch
  class IntegrationTest
    def sign_in(user)
      post login_path, params: { email: user.email, password: TestData::PASSWORD }
    end
  end
end
