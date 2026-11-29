# [ВЛАСНИЙ КОД] Завантаження реальних фото товарів з Wikimedia Commons для демонстраційних даних.
# Для кожного товару виконується пошук за переліком запитів (від точної моделі до загальної категорії).
# Береться перша фотографія JPEG, назва файлу якої містить номер моделі / ключові слова запиту;
# скріншоти, схеми, знімки кристала та вид знизу відкидаються. Файл кешується в db/seed_images/<sku>.jpg,
# джерело записується в db/seed_images/sources.json і ATTRIBUTION.md (автор і ліцензія).
# API Wikimedia обмежує частоту запитів, тому між запитами робиться пауза, а відповідь
# HTTP 429 (Too Many Requests) обробляється очікуванням і повтором.
require "net/http"
require "json"
require "fileutils"
require "set"

class ProductPhotoFetcher
  class RateLimited < StandardError
    attr_reader :retry_after

    def initialize(retry_after)
      @retry_after = retry_after
      super("HTTP 429")
    end
  end

  API = "https://commons.wikimedia.org/w/api.php".freeze
  USER_AGENT = "TechPartsCoursework/1.1 (student coursework, Ruby on Rails seeds; one request per 1.5 s)".freeze
  CACHE_DIR = Rails.root.join("db/seed_images")
  SOURCES = CACHE_DIR.join("sources.json")
  ATTRIBUTION = CACHE_DIR.join("ATTRIBUTION.md")
  MIN_INTERVAL = 1.5 # секунди між запитами
  MAX_RETRIES = 5

  # Слова в назві файлу, що вказують на непридатне фото товару
  EXCLUDED_WORDS = %w[screenshot screen diagram chart graph logo bottom underside back die dieshot xray
                      benchmark map table comparison laptop notebook sodimm phone smartphone tablet echo
                      amazon router console coolant paste motherboards headquarters building booth
                      exhibition expo computex store shop].freeze
  EXCLUDED_PHRASES = ["so dimm"].freeze

  # Файли, які вже відібрано вручну як непридатні (не той товар)
  REJECTED_TITLES = [
    "VT82C694X.jpg", "I Paired AMD Ryzen 7 5700x With Asus Prime A 320M-K Motherboard.jpg",
    "AMD Ryzen 5 7600 bottom IMGP6779 smial wp.jpg", "CPU processor coolant (2026).jpg",
    "Amazon Echo Dot (RS03QR) - motherboard-0557.jpg", "Håkan Lans computer color graphics card Datacolor.jpg",
    "ASUS TUF Gaming motherboards 20190601.jpg", "GIGABYTE P55-UD6 Motherboard Unboxed.jpg",
    "Dell PowerEdge 500SC ATX motherboard front.jpg", "J1900 SoC ITX Mainboard in Micro-ATX Computer Case IMG 1957.JPG",
    "Lian Li Industrial headquarters 20150210.jpg", "Chieftec Touchgehäuse (3333043436).jpg",
    "WD Blue Hard Disk Drive connected to Laptop via USB-C.jpg"
  ].freeze

  # Якщо в запиті немає номера моделі, назва файлу має містити слово, що відповідає категорії товару
  CATEGORY_KEYWORDS = {
    "processors" => %w[cpu processor core ryzen athlon pentium xeon], "gpus" => %w[graphics geforce radeon rtx gtx gpu video],
    "motherboards" => %w[motherboard mainboard], "ram" => %w[ram memory dimm ddr3 ddr4 ddr5 sdram],
    "storage" => %w[ssd hdd drive disk nvme], "psu" => %w[power supply psu netzteil],
    "cases" => %w[case chassis tower], "cooling" => %w[cooler heatsink fan cooling]
  }.freeze

  # Загальні запити, якщо за назвою моделі нічого придатного не знайдено
  CATEGORY_FALLBACK = {
    "processors" => ["Intel Core processor", "AMD Ryzen processor", "desktop CPU"],
    "gpus" => ["GeForce graphics card", "Radeon graphics card", "PCI Express graphics card"],
    "motherboards" => ["Z390 motherboard", "B450 motherboard", "X570 motherboard", "Z490 motherboard"],
    "ram" => ["DDR4 SDRAM", "DIMM memory module"], "storage" => ["hard disk drive", "NVMe SSD"],
    "psu" => ["ATX power supply", "computer power supply"], "cases" => ["ATX computer case", "computer case tower"],
    "cooling" => ["CPU cooler", "CPU heatsink fan"]
  }.freeze

  # offline: true — лише прикріпити фото з кешу db/seed_images, нічого не завантажувати
  def initialize(output: $stdout, offline: false)
    @output = output
    @offline = offline
    @last_request_at = nil
    FileUtils.mkdir_p(CACHE_DIR)
    @sources = File.exist?(SOURCES) ? JSON.parse(File.read(SOURCES)) : {}
    # Фото, які вже використані іншими товарами, повторно не беремо — кожен товар має власне фото
    @used_titles = @sources.select { |sku, _| File.exist?(CACHE_DIR.join("#{sku.downcase}.jpg")) }
                           .map { |_, info| info["title"] }.to_set
  end

  # pinned — назва конкретного файлу на Wikimedia Commons, відібраного вручну (має пріоритет над пошуком)
  def attach(product, queries, pinned: nil)
    @pinned = pinned
    cached = cached_file(product)
    if product.photo.attached?
      # Фото, завантажене менеджером, і актуальне фото з seeds не чіпаємо;
      # фото з seeds, файл якого прибрали з кешу, завантажуємо заново
      return unless seed_photo?(product) && cached.nil?

      product.photo.purge
    end

    path = cached || download_for(product, queries)
    return unless path

    product.photo.attach(io: File.open(path, "rb"), filename: File.basename(path), content_type: "image/jpeg")
    say "  ✓ #{product.sku}#{" — #{@sources.dig(product.sku, 'title')}" unless cached}"
  rescue StandardError => e
    say "  ! #{product.sku}: #{e.class}: #{e.message}"
  end

  # Перелік джерел з автором і ліцензією (лише для файлів, що є в кеші)
  def write_attribution
    lines = @sources.sort.filter_map do |sku, info|
      file = "#{sku.downcase}.jpg"
      next unless File.exist?(CACHE_DIR.join(file))

      "- #{file} — «#{info['title']}», автор: #{info['artist']}, ліцензія: #{info['license']}, #{info['page']}"
    end
    File.write(ATTRIBUTION, "# Джерела фото товарів (Wikimedia Commons)\n\n#{lines.join("\n")}\n")
  end

  private

  def seed_photo?(product)
    product.photo.filename.to_s == "#{product.sku.downcase}.jpg"
  end

  def cached_file(product)
    path = CACHE_DIR.join("#{product.sku.downcase}.jpg")
    path if File.exist?(path)
  end

  def download_for(product, queries)
    return if @offline

    @category = product.category.root.slug
    image = file_info(@pinned) if @pinned
    all_queries = Array(queries) + CATEGORY_FALLBACK.fetch(@category, [])
    all_queries.each do |query|
      break if image

      image = search(query)
    end
    unless image
      say "  – #{product.sku}: придатного фото не знайдено"
      return
    end

    path = CACHE_DIR.join("#{product.sku.downcase}.jpg")
    File.binwrite(path, http_get(image[:url]))
    @sources[product.sku] = image.except(:url).transform_keys(&:to_s)
    @used_titles << image[:title]
    File.write(SOURCES, JSON.pretty_generate(@sources.sort.to_h))
    path
  end

  # Відомості про конкретний файл Commons за його назвою
  def file_info(title)
    params = { action: "query", format: "json", titles: "File:#{title}", prop: "imageinfo",
               iiprop: "url|mime|size|extmetadata", iiurlwidth: 640, iiextmetadatafilter: "Artist|LicenseShortName" }
    uri = URI(API)
    uri.query = URI.encode_www_form(params)
    page = JSON.parse(http_get(uri)).dig("query", "pages")&.values&.first
    return if page.nil? || page.key?("missing") || page["imageinfo"].blank?

    image_hash(page)
  end

  def search(query)
    params = {
      action: "query", format: "json", generator: "search", gsrnamespace: 6, gsrlimit: 20,
      gsrsearch: "#{query} filetype:bitmap", prop: "imageinfo", iiprop: "url|mime|size|extmetadata",
      iiurlwidth: 640, iiextmetadatafilter: "Artist|LicenseShortName"
    }
    uri = URI(API)
    uri.query = URI.encode_www_form(params)
    pages = JSON.parse(http_get(uri)).dig("query", "pages")&.values || []
    page = pages.sort_by { |p| p["index"].to_i }.find do |p|
      title = p["title"].delete_prefix("File:")
      suitable?(p, query) && !@used_titles.include?(title) && !REJECTED_TITLES.include?(title)
    end
    return unless page

    image_hash(page)
  end

  def image_hash(page)
    info = page["imageinfo"][0]
    { title: page["title"].delete_prefix("File:"), url: info["thumburl"] || info["url"], page: info["descriptionurl"],
      artist: plain(info.dig("extmetadata", "Artist", "value")) || "невідомо",
      license: info.dig("extmetadata", "LicenseShortName", "value") || "див. сторінку файлу" }
  end

  # Придатне фото: JPEG щонайменше 400 px завширшки, назва відповідає запиту й не містить стоп-слів
  def suitable?(page, query)
    info = page.dig("imageinfo", 0)
    return false unless info && info["mime"] == "image/jpeg" && info["width"].to_i >= 400

    title = normalize(page["title"].delete_prefix("File:").sub(/\.\w+\z/, ""))
    title_words = title.split
    return false if (title_words & EXCLUDED_WORDS).any?
    return false if EXCLUDED_PHRASES.any? { |phrase| title.include?(phrase) }

    tokens = normalize(query).split.reject { |t| t.length < 2 }
    numeric, words = tokens.partition { |t| t.match?(/\d/) }
    # усі номери моделі (7600, b650, ddr5…) мають бути в назві
    return false unless numeric.all? { |t| title.include?(t) }

    matched = words.count { |t| title.include?(t) }
    return words.empty? || matched >= 1 if numeric.any?

    keywords = CATEGORY_KEYWORDS.fetch(@category.to_s, [])
    return false if keywords.any? && keywords.none? { |k| title_words.include?(k) || title_words.include?("#{k}s") }

    matched >= [words.size, 2].min
  end

  def normalize(text)
    text.to_s.downcase.gsub(/[^a-z0-9]+/, " ").strip
  end

  def http_get(uri, redirects: 3, attempt: 1)
    throttle
    uri = URI(uri)
    request = Net::HTTP::Get.new(uri, "User-Agent" => USER_AGENT)
    response = Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https", open_timeout: 10, read_timeout: 30) do |http|
      http.request(request)
    end

    case response
    when Net::HTTPSuccess then response.body
    when Net::HTTPRedirection
      raise "забагато перенаправлень" if redirects.zero?

      http_get(URI.join(uri.to_s, response["location"]), redirects: redirects - 1, attempt: attempt)
    when Net::HTTPTooManyRequests
      raise "ліміт запитів Wikimedia не знято після #{MAX_RETRIES} спроб" if attempt > MAX_RETRIES

      wait = [[response["retry-after"].to_i, 10 * attempt].max, 120].min
      say "    … Wikimedia просить зачекати, пауза #{wait} с (спроба #{attempt}/#{MAX_RETRIES})"
      sleep wait
      http_get(uri, redirects: redirects, attempt: attempt + 1)
    else
      raise "HTTP #{response.code} для #{uri.host}"
    end
  end

  def throttle
    if @last_request_at
      pause = MIN_INTERVAL - (Process.clock_gettime(Process::CLOCK_MONOTONIC) - @last_request_at)
      sleep pause if pause.positive?
    end
    @last_request_at = Process.clock_gettime(Process::CLOCK_MONOTONIC)
  end

  def plain(html)
    html&.gsub(/<[^>]+>/, "")&.squish.presence
  end

  def say(message)
    @output.puts(message)
  end
end
