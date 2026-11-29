# [ГЕНЕРОВАНО] каркас seeds.rb (rails new); [ВЛАСНЕ] — демонстраційні дані магазину.
# Запуск: bin/rails db:seed (безпечно запускати повторно — використовується find_or_create_by!)
# Фото товарів завантажуються з Wikimedia Commons (див. lib/product_photo_fetcher.rb);
# PHOTOS=0 — без фото; PHOTOS=cache — лише фото, вже збережені в db/seed_images (так працює Render)
require_relative "../lib/product_photo_fetcher"

puts "Користувачі…"
[
  ["admin@techparts.ua",    "Адміністратор",  :admin,    "Admin12345"],
  ["manager@techparts.ua",  "Олена Менеджер", :manager,  "Manager12345"],
  ["customer@techparts.ua", "Іван Покупець",  :customer, "Customer12345"]
].each do |email, name, role, password|
  User.find_or_create_by!(email: email) do |user|
    user.name = name
    user.phone = "+380501234567"
    user.role = role
    user.password = password
    user.password_confirmation = password
  end
end

puts "Категорії…"
def category(name, slug, parent = nil, position = 0)
  Category.find_or_create_by!(slug: slug) do |c|
    c.name = name
    c.parent = parent
    c.position = position
  end
end

category("Процесори", "processors", nil, 1)
category("Відеокарти", "gpus", nil, 2)
category("Материнські плати", "motherboards", nil, 3)
category("Оперативна пам'ять", "ram", nil, 4)
storage = category("Накопичувачі", "storage", nil, 5)
category("SSD", "ssd", storage, 1)
category("HDD", "hdd", storage, 2)
category("Блоки живлення", "psu", nil, 6)
category("Корпуси", "cases", nil, 7)
category("Охолодження", "cooling", nil, 8)

puts "Товари…"
# [категорія, SKU, назва, бренд, ціна, залишок, характеристики]
products = [
  ["processors", "CPU-R5-7600", "AMD Ryzen 5 7600 (AM5, 3.8-5.1 GHz)", "AMD", 8999, 14, { "socket" => "AM5", "cores" => "6 / 12", "frequency" => "3.8-5.1 ГГц" }],
  ["processors", "CPU-R7-7800X3D", "AMD Ryzen 7 7800X3D (AM5, 4.2-5.0 GHz)", "AMD", 18999, 6, { "socket" => "AM5", "cores" => "8 / 16", "frequency" => "4.2-5.0 ГГц" }],
  ["processors", "CPU-R5-5600", "AMD Ryzen 5 5600 (AM4, 3.5-4.4 GHz)", "AMD", 5499, 20, { "socket" => "AM4", "cores" => "6 / 12", "frequency" => "3.5-4.4 ГГц" }],
  ["processors", "CPU-I5-13400F", "Intel Core i5-13400F (LGA1700, 2.5-4.6 GHz)", "Intel", 7799, 11, { "socket" => "LGA1700", "cores" => "10 / 16", "frequency" => "2.5-4.6 ГГц" }],
  ["processors", "CPU-I5-14600K", "Intel Core i5-14600K (LGA1700, 3.5-5.3 GHz)", "Intel", 13499, 4, { "socket" => "LGA1700", "cores" => "14 / 20", "frequency" => "3.5-5.3 ГГц" }],
  ["processors", "CPU-I7-14700K", "Intel Core i7-14700K (LGA1700, 3.4-5.6 GHz)", "Intel", 19999, 0, { "socket" => "LGA1700", "cores" => "20 / 28", "frequency" => "3.4-5.6 ГГц" }],
  ["processors", "CPU-I3-12100F", "Intel Core i3-12100F (LGA1700, 3.3-4.3 GHz)", "Intel", 3999, 25, { "socket" => "LGA1700", "cores" => "4 / 8", "frequency" => "3.3-4.3 ГГц" }],

  ["gpus", "GPU-RTX4060", "ASUS Dual GeForce RTX 4060 8GB", "ASUS", 13999, 9, { "vram" => "8 ГБ GDDR6", "interface" => "PCIe 4.0 x8" }],
  ["gpus", "GPU-RTX4060TI", "MSI GeForce RTX 4060 Ti Ventus 2X 8GB", "MSI", 16999, 5, { "vram" => "8 ГБ GDDR6", "interface" => "PCIe 4.0 x8" }],
  ["gpus", "GPU-RTX4070S", "Gigabyte GeForce RTX 4070 SUPER 12GB", "Gigabyte", 27999, 3, { "vram" => "12 ГБ GDDR6X", "interface" => "PCIe 4.0 x16" }],
  ["gpus", "GPU-RX7600", "Sapphire Pulse Radeon RX 7600 8GB", "Sapphire", 11299, 8, { "vram" => "8 ГБ GDDR6", "interface" => "PCIe 4.0 x8" }],
  ["gpus", "GPU-RX7800XT", "XFX Speedster Radeon RX 7800 XT 16GB", "XFX", 22999, 2, { "vram" => "16 ГБ GDDR6", "interface" => "PCIe 4.0 x16" }],

  ["motherboards", "MB-B650-TUF", "ASUS TUF GAMING B650-PLUS (AM5, DDR5, ATX)", "ASUS", 9999, 7, { "socket" => "AM5", "memory_type" => "DDR5", "form_factor" => "ATX" }],
  ["motherboards", "MB-B550-MSI", "MSI B550 GAMING PLUS (AM4, DDR4, ATX)", "MSI", 4999, 12, { "socket" => "AM4", "memory_type" => "DDR4", "form_factor" => "ATX" }],
  ["motherboards", "MB-B760M-GB", "Gigabyte B760M DS3H (LGA1700, DDR4, mATX)", "Gigabyte", 4399, 10, { "socket" => "LGA1700", "memory_type" => "DDR4", "form_factor" => "mATX" }],
  ["motherboards", "MB-Z790-MSI", "MSI PRO Z790-P WIFI (LGA1700, DDR5, ATX)", "MSI", 9299, 4, { "socket" => "LGA1700", "memory_type" => "DDR5", "form_factor" => "ATX" }],
  ["motherboards", "MB-A620M-ASR", "ASRock A620M-HDV/M.2+ (AM5, DDR5, mATX)", "ASRock", 4599, 9, { "socket" => "AM5", "memory_type" => "DDR5", "form_factor" => "mATX" }],

  ["ram", "RAM-FB-16-D5", "Kingston FURY Beast 16GB (2x8) DDR5-5600", "Kingston", 3199, 30, { "memory_type" => "DDR5", "capacity" => "16 ГБ (2x8)", "speed" => "5600 МГц" }],
  ["ram", "RAM-VG-32-D5", "Corsair Vengeance 32GB (2x16) DDR5-6000", "Corsair", 5999, 15, { "memory_type" => "DDR5", "capacity" => "32 ГБ (2x16)", "speed" => "6000 МГц" }],
  ["ram", "RAM-FB-16-D4", "Kingston FURY Beast 16GB (2x8) DDR4-3200", "Kingston", 1899, 40, { "memory_type" => "DDR4", "capacity" => "16 ГБ (2x8)", "speed" => "3200 МГц" }],
  ["ram", "RAM-RJ-32-D4", "G.Skill Ripjaws V 32GB (2x16) DDR4-3600", "G.Skill", 3499, 18, { "memory_type" => "DDR4", "capacity" => "32 ГБ (2x16)", "speed" => "3600 МГц" }],

  ["ssd", "SSD-980-1T", "Samsung 980 1TB M.2 NVMe", "Samsung", 3799, 22, { "interface" => "M.2 NVMe", "capacity" => "1 ТБ" }],
  ["ssd", "SSD-SN580-500", "WD Blue SN580 500GB M.2 NVMe", "Western Digital", 1799, 35, { "interface" => "M.2 NVMe", "capacity" => "500 ГБ" }],
  ["ssd", "SSD-NV2-2T", "Kingston NV2 2TB M.2 NVMe", "Kingston", 4999, 13, { "interface" => "M.2 NVMe", "capacity" => "2 ТБ" }],
  ["hdd", "HDD-BC-2T", "Seagate BarraCuda 2TB 7200rpm", "Seagate", 2499, 16, { "interface" => "SATA III", "capacity" => "2 ТБ" }],
  ["hdd", "HDD-WB-4T", "WD Blue 4TB 5400rpm", "Western Digital", 3999, 7, { "interface" => "SATA III", "capacity" => "4 ТБ" }],

  ["psu", "PSU-RM750E", "Corsair RM750e 750W 80+ Gold", "Corsair", 4999, 10, { "power" => "750 Вт", "form_factor" => "ATX" }],
  ["psu", "PSU-PP12-650", "be quiet! Pure Power 12 M 650W", "be quiet!", 3699, 8, { "power" => "650 Вт", "form_factor" => "ATX" }],
  ["psu", "PSU-CHT-600", "Chieftec Eco 600W", "Chieftec", 1999, 21, { "power" => "600 Вт", "form_factor" => "ATX" }],

  ["cases", "CASE-H5FLOW", "NZXT H5 Flow (ATX, чорний)", "NZXT", 3999, 6, { "form_factor" => "ATX" }],
  ["cases", "CASE-LL216", "Lian Li Lancool 216 (ATX, чорний)", "Lian Li", 4999, 4, { "form_factor" => "ATX" }],
  ["cases", "CASE-CH360", "DeepCool CH360 (mATX, чорний)", "DeepCool", 3599, 9, { "form_factor" => "mATX" }],

  ["cooling", "COOL-NHD15", "Noctua NH-D15 chromax.black", "Noctua", 5999, 5, { "socket" => "AM4 / AM5 / LGA1700" }],
  ["cooling", "COOL-AK400", "DeepCool AK400", "DeepCool", 1499, 30, { "socket" => "AM4 / AM5 / LGA1700" }],
  ["cooling", "COOL-LF2-240", "Arctic Liquid Freezer II 240", "Arctic", 4399, 3, { "socket" => "AM4 / AM5 / LGA1700" }]
]

products.each do |slug, sku, name, brand, price, stock, specs|
  Product.find_or_create_by!(sku: sku) do |product|
    product.category = Category.find_by!(slug: slug)
    product.name = name
    product.brand = brand
    product.price = price
    product.stock = stock
    product.specs = specs
    product.description = "#{name} — перевірена комплектуюча від бренду #{brand} для збірки та апгрейду ПК. Гарантія 12 місяців."
  end
end

# Пошукові запити для фото (від точної моделі до лінійки товарів)
PHOTO_QUERIES = {
  "CPU-R5-7600" => ["Ryzen 5 7600", "AMD Ryzen 7000"], "CPU-R7-7800X3D" => ["Ryzen 7 7800X3D", "AMD Ryzen 7000"],
  "CPU-R5-5600" => ["Ryzen 5 5600", "AMD Ryzen 5000", "AMD Ryzen 5", "AMD Ryzen"], "CPU-I5-13400F" => ["Core i5-13400", "Intel Core i5 Raptor Lake", "Intel Core i5"],
  "CPU-I5-14600K" => ["Core i5-14600K", "Intel Core i5 LGA 1700"], "CPU-I7-14700K" => ["Core i7-14700K", "Intel Core i7 LGA 1700", "Intel Core i7"],
  "CPU-I3-12100F" => ["Core i3-12100", "Intel Core i3 Alder Lake", "Intel Core i3"],
  "GPU-RTX4060" => ["GeForce RTX 4060", "GeForce RTX 40"], "GPU-RTX4060TI" => ["RTX 4060 Ti", "GeForce RTX 40", "GeForce RTX 30", "GeForce RTX"],
  "GPU-RTX4070S" => ["RTX 4070 Super", "GeForce RTX 4070"], "GPU-RX7600" => ["Radeon RX 7600", "Radeon RX 7000", "Radeon RX 6600", "Radeon RX"],
  "GPU-RX7800XT" => ["Radeon RX 7800 XT", "Radeon RX 6800", "Radeon RX", "AMD Radeon graphics"],
  "MB-B650-TUF" => ["TUF Gaming B650", "B650 motherboard", "X670 motherboard", "TUF Gaming B550", "ROG Strix B550"], "MB-B550-MSI" => ["MSI B550", "AM4 motherboard"],
  "MB-B760M-GB" => ["B760 motherboard", "Gigabyte Z690", "Gigabyte B660", "Gigabyte Z590", "Gigabyte Z490"], "MB-Z790-MSI" => ["Z790 motherboard", "MSI Z690", "MSI motherboard"],
  "MB-A620M-ASR" => ["A620 motherboard", "ASRock B550", "ASRock B450", "A520 motherboard", "B450 motherboard"],
  "RAM-FB-16-D5" => ["Kingston Fury Beast DDR5", "DDR5 SDRAM", "DDR5 memory"], "RAM-VG-32-D5" => ["Corsair Vengeance DDR5", "Corsair Vengeance", "DDR5 SDRAM"],
  "RAM-FB-16-D4" => ["Kingston Fury Beast DDR4", "Kingston HyperX Fury", "DDR4 SDRAM"], "RAM-RJ-32-D4" => ["G.Skill Ripjaws", "DDR4 memory module"],
  "SSD-980-1T" => ["Samsung 980 NVMe", "M.2 NVMe SSD"], "SSD-SN580-500" => ["WD Blue SN580", "M.2 NVMe SSD"],
  "SSD-NV2-2T" => ["Kingston NV2", "M.2 NVMe SSD"], "HDD-BC-2T" => ["Seagate BarraCuda", "3.5 inch hard disk drive"],
  "HDD-WB-4T" => ["WD Blue hard drive", "Western Digital hard disk drive", "3.5 inch hard disk drive"],
  "PSU-RM750E" => ["Corsair RM750", "ATX power supply"], "PSU-PP12-650" => ["be quiet power supply", "ATX power supply"],
  "PSU-CHT-600" => ["Chieftec power supply", "ATX power supply"],
  "CASE-H5FLOW" => ["NZXT H5", "ATX computer case"], "CASE-LL216" => ["Lian Li Lancool", "Lian Li case", "computer case tower"],
  "CASE-CH360" => ["DeepCool case", "micro ATX computer case"],
  "COOL-NHD15" => ["Noctua NH-D15", "CPU tower cooler"], "COOL-AK400" => ["DeepCool AK400", "CPU tower cooler"],
  "COOL-LF2-240" => ["Arctic Liquid Freezer", "AIO liquid cooler"]
}.freeze

# Фото, відібрані вручну на Wikimedia Commons (мають пріоритет над пошуком)
PHOTO_FILES = {
  "MB-Z790-MSI" => "Asus-ROG-Strix-Z390-F-Gaming-Motherboard 20201120 DSC6025.jpg",
  "PSU-CHT-600" => "ATX-Netzteil.jpg",
  "CASE-LL216" => "Cooler Master 690 II Advanced Nvidia Edition Mid Tower.jpg",
  "CASE-CH360" => "TT Chaser A21 face 20141129 1.jpg"
}.freeze

# Імітація популярності для блоку «Популярні товари»
{ "CPU-R5-7600" => 42, "GPU-RTX4060" => 38, "RAM-FB-16-D5" => 35, "SSD-980-1T" => 30,
  "CPU-I5-13400F" => 25, "PSU-RM750E" => 18 }.each do |sku, sold|
  Product.where(sku: sku, sales_count: 0).update_all(sales_count: sold)
end

puts "Демонстраційне замовлення та відгук…"
customer = User.find_by!(email: "customer@techparts.ua")
if customer.orders.none?
  cart = customer.cart || customer.create_cart!
  cart.add_product(Product.find_by!(sku: "SSD-980-1T"), 1)
  cart.add_product(Product.find_by!(sku: "RAM-FB-16-D5"), 2)
  result = PlaceOrder.new(
    user: customer, cart: cart,
    params: { recipient_name: customer.name, phone: customer.phone, delivery_type: "nova_poshta",
              city: "Київ", address: "Відділення №12", payment_method: "cash_on_delivery" }
  ).call
  raise result.error.to_s unless result.success?

  result.order.change_status!("completed", by: User.find_by!(email: "manager@techparts.ua"))
  Review.create!(user: customer, product: Product.find_by!(sku: "SSD-980-1T"), rating: 5,
                 body: "Швидкий накопичувач, система вантажиться за секунди. Рекомендую!", approved: true)
end

puts "Замовлення з оплатою карткою (демонстрація FR-8)…"
unless customer.orders.payment_card.exists?
  cart = customer.cart || customer.create_cart!
  cart.add_product(Product.find_by!(sku: "CPU-R5-7600"), 1)
  cart.add_product(Product.find_by!(sku: "MB-B650-TUF"), 1)
  result = PlaceOrder.new(
    user: customer, cart: cart,
    params: { recipient_name: customer.name, phone: customer.phone, delivery_type: "nova_poshta",
              city: "Львів", address: "Відділення №3", payment_method: "card" }
  ).call
  raise result.error.to_s unless result.success?

  payment = CardPayment.new(order: result.order, number: CardPayment::SUCCESS_TEST_CARD,
                            expiry: 1.year.from_now.strftime("%m/%y"), cvv: "123", holder: "IVAN POKUPETS").call
  raise payment.error.to_s unless payment.success?
end

puts "Звернення через форму зворотного зв'язку (демонстрація FR-6)…"
unless ContactMessage.exists?
  answered = ContactMessage.create!(
    user: customer, name: customer.name, email: customer.email, subject: "Підбір комплектуючих",
    body: "Чи підійде процесор AMD Ryzen 5 7600 до материнської плати MSI B550 GAMING PLUS?"
  )
  answered.answer!("Ні: Ryzen 5 7600 має сокет AM5, а MSI B550 — сокет AM4. Радимо ASUS TUF GAMING B650-PLUS.")
  ContactMessage.create!(name: "Олег", email: "oleg@example.com", subject: "Доставка та оплата",
                         body: "Скільки коштує доставка Новою поштою до Одеси?")
end

if ENV["PHOTOS"] == "0"
  puts "Фото товарів пропущено (PHOTOS=0)."
else
  puts "Фото товарів (Wikimedia Commons)…"
  fetcher = ProductPhotoFetcher.new(offline: ENV["PHOTOS"] == "cache")
  Product.includes(category: :parent).with_attached_photo.find_each do |product|
    fetcher.attach(product, PHOTO_QUERIES[product.sku], pinned: PHOTO_FILES[product.sku])
  end
  fetcher.write_attribution
end

puts "Готово. Користувачі: admin@techparts.ua / Admin12345, manager@techparts.ua / Manager12345, customer@techparts.ua / Customer12345"
