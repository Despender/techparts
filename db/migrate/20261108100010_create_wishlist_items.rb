# [ГЕНЕРОВАНО] `rails g model WishlistItem`; [ВЛАСНЕ] — унікальна пара «користувач — товар»
class CreateWishlistItems < ActiveRecord::Migration[7.2]
  def change
    create_table :wishlist_items do |t|
      t.references :user, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true

      t.timestamps
    end
    add_index :wishlist_items, %i[user_id product_id], unique: true
  end
end
