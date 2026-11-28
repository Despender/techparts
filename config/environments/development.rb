# [ГЕНЕРОВАНО] rails new (скорочено)
require "active_support/core_ext/integer/time"

Rails.application.configure do
  config.enable_reloading = true
  config.eager_load = false
  config.consider_all_requests_local = true
  config.server_timing = true
  config.cache_store = :null_store
  config.active_support.deprecation = :log
  config.active_record.migration_error = :page_load
  config.active_record.verbose_query_logs = true
  config.assets.quiet = true
  # [ВЛАСНЕ] Кеш Sprockets у пам'яті: на Windows файловий кеш (tmp/cache) інколи блокується
  # антивірусом або OneDrive і дає Errno::EACCES під час перейменування файлу.
  config.assets.configure { |env| env.cache = Sprockets::Cache::MemoryStore.new(2000) }
  config.active_storage.service = :local
  config.action_controller.raise_on_missing_callback_actions = true
end
