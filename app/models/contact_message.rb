# [ВЛАСНИЙ КОД] Звернення через форму зворотного зв'язку (FR-6). Менеджер змінює статус і відповідає;
# зареєстрований покупець бачить відповідь у розділі «Мої звернення».
class ContactMessage < ApplicationRecord
  belongs_to :user, optional: true

  # received — нове, in_progress — у роботі, answered — відповідь надано
  enum :status, { received: 0, in_progress: 1, answered: 2 }, validate: true

  STATUS_LABELS = { "received" => "Нове", "in_progress" => "У роботі", "answered" => "Відповідь надано" }.freeze
  SUBJECTS = ["Підбір комплектуючих", "Наявність і ціни", "Доставка та оплата", "Повернення й гарантія", "Інше"].freeze

  before_validation { self.email = email.to_s.strip.downcase }

  validates :name, presence: true, length: { maximum: 100 }
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :subject, presence: true, length: { maximum: 120 }
  validates :body, presence: true, length: { minimum: 10, maximum: 2000 }
  validates :reply, length: { maximum: 2000 }

  scope :newest_first, -> { order(created_at: :desc, id: :desc) }

  def status_label
    STATUS_LABELS.fetch(status, status)
  end

  # Відповідь менеджера: зберігає текст, час відповіді й переводить звернення у статус «Відповідь надано»
  def answer!(text)
    update!(reply: text, replied_at: Time.current, status: :answered)
  end
end
