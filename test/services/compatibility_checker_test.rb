# [ВЛАСНИЙ КОД] Модульні тести перевірки сумісності комплектуючих (FR-4)
require "test_helper"

class CompatibilityCheckerTest < ActiveSupport::TestCase
  setup do
    @cpus = create_category(slug: "processors", name: "Процесори")
    @boards = create_category(slug: "motherboards", name: "Материнські плати")
    @ram = create_category(slug: "ram", name: "Оперативна пам'ять")
  end

  test "попереджає про різні сокети процесора й плати" do
    cpu = create_product(category: @cpus, name: "Ryzen 5 7600", specs: { "socket" => "AM5" })
    board = create_product(category: @boards, name: "MSI B550", specs: { "socket" => "AM4", "memory_type" => "DDR4" })
    warnings = CompatibilityChecker.new([cpu, board]).warnings
    assert_equal 1, warnings.size
    assert_match "AM5", warnings.first
  end

  test "попереджає про несумісний тип пам'яті" do
    board = create_product(category: @boards, specs: { "socket" => "AM5", "memory_type" => "DDR5" })
    ram = create_product(category: @ram, specs: { "memory_type" => "DDR4" })
    assert_match "DDR4", CompatibilityChecker.new([board, ram]).warnings.first
  end

  test "сумісний набір не дає попереджень" do
    cpu = create_product(category: @cpus, specs: { "socket" => "AM5" })
    board = create_product(category: @boards, specs: { "socket" => "AM5", "memory_type" => "DDR5" })
    ram = create_product(category: @ram, specs: { "memory_type" => "DDR5" })
    assert_empty CompatibilityChecker.new([cpu, board, ram]).warnings
  end
end
