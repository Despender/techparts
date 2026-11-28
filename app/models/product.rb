# [ВЛАСНИЙ КОД] Товар (комплектуюча). Характеристики зберігаються в JSON-полі specs.
class Product < ApplicationRecord
  belongs_to :category
  has_many :cart_items, dependent: :destroy
  has_many :order_items, dependent: :restrict_with_error
  has_many :reviews, dependent: :destroy
  has_many :wishlist_items, dependent: :destroy
  has_one_attached :photo # фото товару (Active Storage), FR-2

  # Характеристики, за якими працює фільтр у бічній панелі
  FILTERABLE_SPECS = %w[socket memory_type form_factor interface].freeze
  SPEC_LABELS = {
    "socket" => "Сокет", "memory_type" => "Тип пам'яті", "form_factor" => "Форм-фактор",
    "interface" => "Інтерфейс", "cores" => "Ядра / потоки", "frequency" => "Частота",
    "capacity" => "Обсяг", "vram" => "Відеопам'ять", "power" => "Потужність",
    "speed" => "Швидкість"
  }.freeze

  validates :sku, presence: true, uniqueness: true
  validates :name, :brand, presence: true
  validates :price, numericality: { greater_than: 0 }
  validates :stock, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validate :photo_format

  scope :published, -> { where(published: true) }
  scope :in_stock, -> { where("products.stock > 0") }
  scope :newest, -> { order(created_at: :desc, id: :desc) }
  scope :popular, -> { order(sales_count: :desc, id: :asc) }

  # Пошук за назвою, брендом та артикулом (FR-3.2)
  def self.search(query)
    query = query.to_s.strip
    return all if query.blank?

    pattern = "%#{ActiveRecord::Base.sanitize_sql_like(query.downcase)}%"
    where("LOWER(products.name) LIKE :q OR LOWER(products.brand) LIKE :q OR LOWER(products.sku) LIKE :q", q: pattern)
  end

  # Фільтр за значенням характеристики з JSON-поля
  def self.with_spec(key, value)
    return all unless FILTERABLE_SPECS.include?(key.to_s) && value.present?

    if connection.adapter_name.downcase.include?("postg")
      where("products.specs ->> ? = ?", key.to_s, value.to_s)
    else
      where("json_extract(products.specs, ?) = ?", "$.#{key}", value.to_s)
    end
  end

  def self.spec_label(key)
    SPEC_LABELS.fetch(key.to_s) { key.to_s.tr("_", " ").capitalize }
  end

  def spec(key)
    (specs || {})[key.to_s]
  end

  def available?
    stock.to_i.positive?
  end

  def average_rating
    reviews.approved.average(:rating)&.round(1)
  end

  # Віртуальне поле для форми: рядки «ключ: значення»
  def specs_text
    (specs || {}).map { |key, value| "#{key}: #{value}" }.join("\n")
  end

  PHOTO_TYPES = %w[image/jpeg image/png image/webp].freeze

  def specs_text=(text)
    self.specs = text.to_s.lines.each_with_object({}) do |line, hash|
      key, value = line.split(":", 2).map(&:strip)
      hash[key] = value if key.present? && value.present?
    end
  end

  private

  def photo_format
    return unless photo.attached?

    errors.add(:photo, "має бути у форматі JPEG, PNG або WebP") unless PHOTO_TYPES.include?(photo.blob.content_type)
    errors.add(:photo, "не може бути більшим за 5 МБ") if photo.blob.byte_size > 5.megabytes
  end
end
