# TechParts — інтернет-магазин комп'ютерних комплектуючих (Ruby on Rails)

Курсова робота з дисципліни «Технологія компонентного програмування», варіант 71.
Застосунок реалізує сім обов'язкових функцій інтернет-магазину та перевірку сумісності комплектуючих.

## Вимоги
* Ruby 3.3 (на Windows — RubyInstaller with Devkit), Bundler
* Rails 7.2 і решта залежностей встановлюються командою `bundle install`
* СУБД SQLite — окремий сервер не потрібен

## Запуск
```bash
bundle install
ruby bin/rails db:migrate db:seed     # таблиці + демонстраційні дані та фото товарів
ruby bin/rails server                 # http://localhost:3000
```
`db:seed` завантажує фото товарів з Wikimedia Commons (потрібен інтернет) і зберігає їх у `db/seed_images/`
разом з авторством (`db/seed_images/ATTRIBUTION.md`). Без інтернету: `set PHOTOS=0` (Windows) або
`PHOTOS=0 ruby bin/rails db:seed` — товари матимуть іконки-заглушки, фото можна завантажити в адмін-панелі.

## Тести
```bash
ruby bin/rails test
```
Модульні тести моделей і сервісів (`test/models`, `test/services`) та інтеграційні тести сценаріїв
(`test/integration`). На GitHub тести запускаються автоматично (`.github/workflows/ci.yml`).

## Демо-акаунти
| Роль | E-mail | Пароль |
|------|--------|--------|
| Адміністратор | admin@techparts.ua | Admin12345 |
| Менеджер | manager@techparts.ua | Manager12345 |
| Покупець | customer@techparts.ua | Customer12345 |

Тестові картки для оплати (демонстраційний режим, кошти не списуються):
`4242 4242 4242 4242` — успішна оплата, `4000 0000 0000 0002` — відмова банку; термін дії — будь-яка майбутня дата, CVV — 3 цифри.

## Функції та де вони в коді
| Функція (вимога) | Реалізація |
|---|---|
| Реєстрація й автентифікація, ролі (FR-1) | `User`, `UsersController`, `SessionsController`, `has_secure_password` |
| Наповнення товару з фото (FR-2) | `Admin::ProductsController`, `Admin::CategoriesController`, `Product` (`has_one_attached :photo`) |
| Каталог, пошук, фільтри (FR-3) | `ProductsController`, `Product.search`, `Product.with_spec` |
| Кошик і перевірка сумісності (FR-4) | `Cart`, `CartItem`, `CartItemsController`, `CompatibilityChecker` |
| Відгуки з модерацією (FR-5) | `Review`, `ReviewsController`, `Admin::ReviewsController` |
| Зворотний зв'язок (FR-6) | `ContactMessage`, `ContactMessagesController`, `Admin::ContactMessagesController` |
| Вибір доставки (FR-7) | `Order.delivery_cost_for`, `PlaceOrder`, `orders/new` |
| Оплата карткою (FR-8) | `CardPayment`, `Payment`, `PaymentsController` |
| Обробка замовлень (FR-9) | `Admin::OrdersController`, `Order#change_status!`, `OrderStatusChange` |
| Адміністрування й звіти (FR-10) | `Admin::UsersController`, `Admin::ReportsController` |

## Розгортання на Render
Репозиторій містить `Dockerfile`, `bin/docker-entrypoint` і `render.yaml` (Blueprint).
1. Залити зміни на GitHub (`git push`).
2. На https://dashboard.render.com: **New → Blueprint** → підключити GitHub і репозиторій `techparts` → гілка `main` → **Deploy Blueprint**.
3. Render збирає образ Docker (`bundle install`, `assets:precompile`), а під час запуску контейнер виконує
   `db:migrate`, запускає Puma і паралельно у фоні `db:seed` (фото беруться з `db/seed_images`, змінна `PHOTOS=cache`).
4. Застосунок доступний за адресою виду `https://techparts-xxxx.onrender.com`; кожен push у `main` розгортається автоматично.

Обмеження безкоштовного плану: сервіс «засинає» після 15 хв без запитів (перший запит — близько хвилини),
файлова система тимчасова, тож база SQLite відновлюється з демонстраційних даних після кожного перезапуску.

## Структура та походження коду
Кожен файл має в першому рядку позначку `[ГЕНЕРОВАНО]` (каркас, який створюють генератори Rails)
або `[ВЛАСНИЙ КОД]`. Дерево файлів — у `docs/STRUCTURE.md`, використані інструменти Rails — у `docs/RAILS_TOOLS.md`.
