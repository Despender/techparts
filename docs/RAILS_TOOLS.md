# Інструменти Ruby on Rails, використані в проєкті

| Інструмент / підхід | Що це | Де використано |
|---|---|---|
| **MVC** | Model — дані й правила, View — шаблони ERB, Controller — обробка запитів | `app/models`, `app/views`, `app/controllers` |
| **Маршрутизація (routes)** | `resources`, вкладені ресурси, `namespace :admin`, іменовані маршрути | `config/routes.rb` |
| **Міграції** | Версіонована зміна схеми БД | `db/migrate/*` |
| **Active Record (ORM)** | Модель ↔ таблиця, атрибути створюються автоматично | усі класи в `app/models` |
| **Зв'язки** | `belongs_to`, `has_many`, `has_one`, `has_many :through`, самопосилання | `Category` (parent/children), `Order`→`OrderItem`, `User`→`Cart` |
| **Валідації** | `presence`, `uniqueness`, `format`, `numericality`, власні `validate` | `User`, `Product`, `Order`, `Review`, `CartItem` |
| **enum** | Статуси й типи як іменовані цілі числа | `User#role`, `Order#status/delivery_type/payment_method` |
| **scope** | Іменовані запити, що комбінуються | `Product.published`, `.in_stock`, `.popular`, `.newest` |
| **has_secure_password** | Хешування пароля (bcrypt), `authenticate` | `User` |
| **Strong Parameters** | Білий список параметрів форм | `params.require(...).permit(...)` у контролерах |
| **Фільтри (before_action)** | Перевірка входу й ролей перед діями | `require_login`, `require_staff`, `require_admin` |
| **Сесії та flash** | Стан між запитами, повідомлення | гостьовий кошик, вхід, `notice/alert/warning` |
| **Шаблони ERB, layout, partials** | Динамічний HTML, спільна «обгортка», повторно використовувані фрагменти | `layouts/application`, `layouts/admin`, `shared/_product_card` |
| **Form helpers** | `form_with`, `button_to`, `select_tag` тощо; CSRF-токен додається автоматично | усі форми |
| **Helpers** | Методи для шаблонів | `ApplicationHelper` (`price`, `stock_label`, …) |
| **Hotwire Turbo** | Швидкі переходи без повного перезавантаження | `app/javascript/application.js` |
| **Asset pipeline / importmap** | CSS і JS без збирання | `app/assets/stylesheets/application.css`, `config/importmap.rb` |
| **I18n** | Українські повідомлення валідації й назви атрибутів | `config/locales/uk.yml` |
| **Сервіс-об'єкти (PORO)** | Складна бізнес-логіка поза контролерами | `PlaceOrder`, `CardPayment`, `CompatibilityChecker` |
| **Транзакції** | Атомарне оформлення замовлення | `PlaceOrder` (`ActiveRecord::Base.transaction`) |
| **respond_to / send_data** | Відповідь у різних форматах (HTML / CSV) | `Admin::ReportsController` |
| **Seeds** | Початкові демонстраційні дані | `db/seeds.rb` |
| **Active Storage** | Зберігання завантажених файлів і зв'язок з моделлю | `Product` (`has_one_attached :photo`), форма товару |
| **Minitest** | Модульні та інтеграційні тести | `test/models`, `test/services`, `test/integration` |
| **GitHub Actions** | Автоматичний запуск тестів на кожен push | `.github/workflows/ci.yml` |
| **Docker, Render** | Контейнеризація та хмарне розгортання | `Dockerfile`, `bin/docker-entrypoint`, `render.yaml` |
