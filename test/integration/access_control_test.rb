# [ВЛАСНИЙ КОД] Інтеграційні тести реєстрації та розмежування доступу за ролями (FR-1, FR-10)
require "test_helper"

class AccessControlTest < ActionDispatch::IntegrationTest
  test "реєстрація створює покупця й одразу виконує вхід" do
    assert_difference("User.count", 1) do
      post users_path, params: { user: { name: "Марія", email: "maria@example.com", phone: "+380671112233",
                                         password: "Secret123", password_confirmation: "Secret123" } }
    end
    assert_redirected_to root_path
    get orders_path
    assert_response :success
  end

  test "покупець не має доступу до адмін-панелі" do
    sign_in create_user
    get admin_root_path
    assert_redirected_to root_path
  end

  test "менеджер має доступ до адмін-панелі, але не до звітів" do
    sign_in create_user(role: :manager)
    get admin_root_path
    assert_response :success
    get admin_report_path
    assert_redirected_to admin_root_path
  end

  test "головна сторінка й каталог доступні гостю" do
    create_product(name: "Kingston FURY Beast 16GB")
    get root_path
    assert_response :success
    get products_path(q: "Kingston")
    assert_select "h3", /Kingston/
  end
end
