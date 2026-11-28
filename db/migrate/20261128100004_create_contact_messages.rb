# [ГЕНЕРОВАНО] `rails g model ContactMessage`; [ВЛАСНЕ] — поля звернення та відповіді менеджера (FR-6)
class CreateContactMessages < ActiveRecord::Migration[7.2]
  def change
    create_table :contact_messages do |t|
      t.references :user, foreign_key: true
      t.string   :name, null: false
      t.string   :email, null: false
      t.string   :subject, null: false
      t.text     :body, null: false
      t.integer  :status, null: false, default: 0
      t.text     :reply
      t.datetime :replied_at

      t.timestamps
    end
    add_index :contact_messages, :status
  end
end
