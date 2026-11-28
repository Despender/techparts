# [ВЛАСНИЙ КОД] Зворотний зв'язок (FR-6): форма звернення для всіх відвідувачів і список звернень покупця
class ContactMessagesController < ApplicationController
  before_action :require_login, only: :index

  def index
    @messages = current_user.contact_messages.newest_first
  end

  def new
    @message = ContactMessage.new(name: current_user&.name, email: current_user&.email,
                                  subject: params[:subject].presence || ContactMessage::SUBJECTS.first)
  end

  def create
    @message = ContactMessage.new(message_params)
    @message.user = current_user

    if @message.save
      target = logged_in? ? contact_messages_path : root_path
      redirect_to target, notice: "Дякуємо! Звернення №#{@message.id} отримано, менеджер відповість найближчим часом.",
                          status: :see_other
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def message_params
    params.require(:contact_message).permit(:name, :email, :subject, :body)
  end
end
