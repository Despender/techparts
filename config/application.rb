# [ГЕНЕРОВАНО] rails new; [ВЛАСНЕ] — часовий пояс, локаль uk, підключення лише потрібних фреймворків
require_relative "boot"

require "rails"
require "active_model/railtie"
require "active_job/railtie"
require "active_record/railtie"
require "active_storage/engine" # [ВЛАСНЕ] зберігання фото товарів
require "action_controller/railtie"
require "action_view/railtie"
require "sprockets/railtie"

Bundler.require(*Rails.groups)

module TechParts
  class Application < Rails::Application
    config.load_defaults 7.2

    # [ВЛАСНЕ]
    config.time_zone = "Europe/Kyiv" # ідентифікатор IANA: є і в tzinfo-data (Windows), і в tzdata (Linux)
    config.i18n.default_locale = :uk
    config.i18n.available_locales = %i[uk en]
    config.i18n.fallbacks = [:en]

    # Фото товарів зберігаються як оригінали: аналіз зображень і варіанти не потрібні,
    # тому зовнішні бібліотеки обробки зображень (libvips/ImageMagick) не встановлюються.
    config.active_storage.analyzers = []
    config.active_storage.previewers = []
  end
end
