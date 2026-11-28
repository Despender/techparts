# [ВЛАСНИЙ КОД] Модульні тести звернення (FR-6)
require "test_helper"

class ContactMessageTest < ActiveSupport::TestCase
  test "звернення потребує імені, коректного email, теми й тексту від 10 символів" do
    message = ContactMessage.new(name: "", email: "wrong", subject: "", body: "коротко")
    assert_not message.valid?
    assert_equal %i[body email name subject].sort, message.errors.attribute_names.uniq.sort
  end

  test "відповідь менеджера змінює статус і час відповіді" do
    message = ContactMessage.create!(name: "Олег", email: "Oleg@Example.com", subject: "Інше",
                                     body: "Чи буде знову в наявності RTX 4070?")
    assert message.received?
    assert_equal "oleg@example.com", message.email

    message.answer!("Очікуємо поставку наступного тижня.")
    assert message.answered?
    assert_not_nil message.replied_at
  end
end
