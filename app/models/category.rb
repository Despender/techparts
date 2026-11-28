# [ВЛАСНИЙ КОД] Категорія товарів; самопосилання parent → дерево категорій (FR-3.1)
class Category < ApplicationRecord
  belongs_to :parent, class_name: "Category", optional: true
  has_many :children, class_name: "Category", foreign_key: :parent_id,
                      inverse_of: :parent, dependent: :restrict_with_error
  has_many :products, dependent: :restrict_with_error

  validates :name, presence: true, length: { maximum: 100 }
  validates :slug, presence: true, uniqueness: true,
                   format: { with: /\A[a-z0-9\-]+\z/, message: "може містити лише латинські літери, цифри та дефіс" }
  validate :parent_is_not_self_or_descendant

  scope :roots, -> { where(parent_id: nil) }
  scope :ordered, -> { order(:position, :name) }

  def root
    parent ? parent.root : self
  end

  # id категорії і всіх вкладених
  def subtree_ids
    [id] + children.flat_map(&:subtree_ids)
  end

  def full_name
    parent ? "#{parent.name} → #{name}" : name
  end

  private

  def parent_is_not_self_or_descendant
    return if parent_id.blank? || !persisted?

    errors.add(:parent_id, "не може бути самою категорією або її нащадком") if subtree_ids.include?(parent_id)
  end
end
