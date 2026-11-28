# [ГЕНЕРОВАНО] Стандартний Gemfile, який створює `rails new` (набір залежностей скорочено під MVP)
source "https://rubygems.org"

gem "rails", "~> 7.2.0"          # сам фреймворк Ruby on Rails
gem "sprockets-rails"            # конвеєр ресурсів (CSS/JS)
gem "sqlite3", ">= 1.4"          # СУБД для MVP (у SRS — PostgreSQL, див. config/database.yml)
gem "puma", ">= 5.0"             # веб-сервер
gem "importmap-rails"            # підключення JS без збирання
gem "turbo-rails"                # Hotwire Turbo (SPA-подібні переходи)
gem "bcrypt", "~> 3.1.7"         # хешування паролів для has_secure_password
gem "csv"                        # [ВЛАСНЕ] експорт звітів у CSV (FR-4.5)
gem "tzinfo-data", platforms: %i[windows jruby]
