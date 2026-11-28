# [ВЛАСНИЙ КОД] Інтеграційний тест зворотного зв'язку: звернення → відповідь менеджера → покупець бачить відповідь
require "test_helper"

class ContactMessagesTest < ActionDispatch::IntegrationTest
  test "гість надсилає звернення" do
    get contacts_path
    assert_response :success
    assert_difference("ContactMessage.count", 1) do
      post contact_messages_path, params: { contact_message: { name: "Олег", email: "oleg@example.com",
                                                               subject: "Інше", body: "Чи є знижки на збірку ПК?" } }
    end
    assert_redirected_to root_path
  end

  test "некоректне звернення не зберігається" do
    assert_no_difference("ContactMessage.count") do
      post contact_messages_path, params: { contact_message: { name: "", email: "x", subject: "Інше", body: "" } }
    end
    assert_response :unprocessable_entity
  end

  test "менеджер відповідає, і покупець бачить відповідь у своїх зверненнях" do
    customer = create_user
    manager = create_user(role: :manager)

    sign_in customer
    post contact_messages_path, params: { contact_message: { name: customer.name, email: customer.email,
                                                             subject: "Підбір комплектуючих", body: "Яка плата підійде до Ryzen 5 7600?" } }
    message = customer.contact_messages.last
    delete logout_path

    sign_in manager
    patch admin_contact_message_path(message), params: { contact_message: { reply: "Підійде будь-яка плата з сокетом AM5." } }
    assert message.reload.answered?
    delete logout_path

    sign_in customer
    get contact_messages_path
    assert_match "сокетом AM5", response.body
  end
end
