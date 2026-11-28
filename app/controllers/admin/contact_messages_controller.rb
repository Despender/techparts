# [ВЛАСНИЙ КОД] Обробка звернень менеджером (FR-6): перегляд, зміна статусу, відповідь
module Admin
  class ContactMessagesController < BaseController
    def index
      @messages = ContactMessage.includes(:user).newest_first
      @messages = @messages.where(status: params[:status]) if ContactMessage.statuses.key?(params[:status])
    end

    def show
      @message = ContactMessage.find(params[:id])
      @message.update!(status: :in_progress) if @message.received?
    end

    def update
      @message = ContactMessage.find(params[:id])
      reply = params.dig(:contact_message, :reply).to_s.strip

      if reply.present?
        @message.answer!(reply)
        redirect_to admin_contact_message_path(@message), notice: "Відповідь збережено.", status: :see_other
      elsif ContactMessage.statuses.key?(params.dig(:contact_message, :status))
        @message.update!(status: params[:contact_message][:status])
        redirect_to admin_contact_message_path(@message), notice: "Статус звернення змінено.", status: :see_other
      else
        redirect_to admin_contact_message_path(@message), alert: "Введіть текст відповіді.", status: :see_other
      end
    end
  end
end
