# [ГЕНЕРОВАНО] каркас хелпера (rails new); [ВЛАСНЕ] — форматування цін, статусів, іконок товарів
module ApplicationHelper
  PART_ICONS = {
    "processors" => "🧠", "gpus" => "🎮", "motherboards" => "🧩", "ram" => "💾",
    "storage" => "💽", "psu" => "🔋", "cases" => "🖥️", "cooling" => "❄️"
  }.freeze

  def price(amount)
    "#{number_with_delimiter(amount.to_d.round(0).to_i, delimiter: "\u00A0")}\u00A0₴"
  end

  def format_time(time)
    time.in_time_zone.strftime("%d.%m.%Y %H:%M")
  end

  def stars(rating)
    full = rating.to_f.round
    "★" * full + "☆" * (5 - full)
  end

  def part_icon(product)
    PART_ICONS.fetch(product.category.root.slug, "📦")
  end

  # Фото товару: завантажене (Active Storage) → посилання → заглушка з іконкою категорії
  def product_image(product)
    if product.photo.attached? && product.photo.persisted?
      image_tag(product.photo, alt: product.name, loading: "lazy")
    elsif product.image_url.to_s.start_with?("http")
      image_tag(product.image_url, alt: product.name, loading: "lazy")
    else
      content_tag(:span, part_icon(product), class: "placeholder")
    end
  end

  def stock_label(product)
    if product.stock <= 0
      content_tag(:span, "Немає в наявності", class: "stock stock-out")
    elsif product.stock <= 5
      content_tag(:span, "Закінчується (#{product.stock} шт.)", class: "stock stock-low")
    else
      content_tag(:span, "В наявності", class: "stock stock-in")
    end
  end

  def status_badge(order)
    content_tag(:span, order.status_label, class: "badge badge-#{order.status}")
  end

  def category_options
    Category.includes(:parent).ordered.map { |category| [category.full_name, category.id] }
  end
end
