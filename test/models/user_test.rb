# [ВЛАСНИЙ КОД] Модульні тести моделі User (FR-1)
require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "новий користувач отримує роль покупця" do
    assert create_user.customer?
  end

  test "email унікальний без урахування регістру" do
    create_user(email: "buyer@example.com")
    duplicate = User.new(name: "Інший", email: "BUYER@example.com", phone: "+380501234567",
                         password: "Password123", password_confirmation: "Password123")
    assert_not duplicate.valid?
    assert duplicate.errors[:email].any?
  end

  test "пароль має містити щонайменше 8 символів, літери й цифри" do
    user = User.new(name: "Тест", email: "a@example.com", phone: "+380501234567")
    %w[short1 onlyletters 12345678].each do |password|
      user.password = user.password_confirmation = password
      assert_not user.valid?, "пароль #{password} не мав пройти перевірку"
    end
    user.password = user.password_confirmation = "Secret123"
    assert user.valid?
  end

  test "обліковий запис блокується після 5 невдалих спроб входу" do
    user = create_user
    4.times { user.register_failed_attempt! }
    assert_not user.reload.locked?
    user.register_failed_attempt!
    assert user.reload.locked?
    user.reset_failed_attempts!
    assert_not user.reload.locked?
  end
end
