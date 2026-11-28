# [ГЕНЕРОВАНО] `rails g model Review`; [ВЛАСНЕ] — оцінка, текст, прапорець модерації
class CreateReviews < ActiveRecord::Migration[7.2]
  def change
    create_table :reviews do |t|
      t.references :user, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
      t.integer :rating, null: false
      t.text    :body
      t.boolean :approved, null: false, default: false

      t.timestamps
    end
    add_index :reviews, %i[user_id product_id], unique: true
  end
end
