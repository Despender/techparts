# [ВЛАСНИЙ КОД] Проста перевірка сумісності комплектуючих у кошику (UC-04.3, FR-4.4).
# Порівнює сокет процесора з материнською платою та тип пам'яті плати з модулями RAM.
class CompatibilityChecker
  def initialize(products)
    @products = products
  end

  def warnings
    result = []

    parts("processors").product(parts("motherboards")).each do |cpu, board|
      next unless mismatch?(cpu.spec("socket"), board.spec("socket"))

      result << "Процесор «#{cpu.name}» (сокет #{cpu.spec('socket')}) несумісний з платою «#{board.name}» (сокет #{board.spec('socket')})."
    end

    parts("motherboards").product(parts("ram")).each do |board, ram|
      next unless mismatch?(board.spec("memory_type"), ram.spec("memory_type"))

      result << "Пам'ять «#{ram.name}» (#{ram.spec('memory_type')}) несумісна з платою «#{board.name}» (#{board.spec('memory_type')})."
    end

    result.uniq
  end

  private

  def parts(root_slug)
    @products.select { |product| product.category.root.slug == root_slug }
  end

  def mismatch?(a, b)
    a.present? && b.present? && a != b
  end
end
