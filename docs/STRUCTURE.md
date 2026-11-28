# Структура проєкту та походження файлів

Позначки `[ГЕНЕРОВАНО]` / `[ВЛАСНИЙ КОД]` також стоять у першому рядку кожного файлу.

## Дерево файлів

```
techparts/
  .dockerignore
  .gitignore
  Dockerfile
  Gemfile
  Gemfile.lock
  Rakefile
  config.ru
  render.yaml
  .github/
    workflows/
      ci.yml
  app/
    assets/
      config/
        manifest.js
      images/
      stylesheets/
        application.css
    controllers/
      application_controller.rb
      cart_items_controller.rb
      carts_controller.rb
      contact_messages_controller.rb
      home_controller.rb
      orders_controller.rb
      payments_controller.rb
      products_controller.rb
      reviews_controller.rb
      sessions_controller.rb
      users_controller.rb
      wishlist_items_controller.rb
      admin/
        base_controller.rb
        categories_controller.rb
        contact_messages_controller.rb
        dashboard_controller.rb
        orders_controller.rb
        products_controller.rb
        reports_controller.rb
        reviews_controller.rb
        users_controller.rb
    helpers/
      application_helper.rb
    javascript/
      application.js
    models/
      application_record.rb
      cart.rb
      cart_item.rb
      category.rb
      contact_message.rb
      order.rb
      order_item.rb
      order_status_change.rb
      payment.rb
      product.rb
      review.rb
      user.rb
      wishlist_item.rb
    services/
      card_payment.rb
      compatibility_checker.rb
      place_order.rb
    views/
      admin/
        categories/
          _form.html.erb
          edit.html.erb
          index.html.erb
          new.html.erb
        contact_messages/
          index.html.erb
          show.html.erb
        dashboard/
          index.html.erb
        orders/
          index.html.erb
          show.html.erb
        products/
          _form.html.erb
          edit.html.erb
          index.html.erb
          new.html.erb
        reports/
          show.html.erb
        reviews/
          index.html.erb
        users/
          index.html.erb
      carts/
        show.html.erb
      contact_messages/
        index.html.erb
        new.html.erb
      home/
        index.html.erb
      layouts/
        admin.html.erb
        application.html.erb
      orders/
        index.html.erb
        new.html.erb
        show.html.erb
      payments/
        new.html.erb
      products/
        _filters.html.erb
        _pagination.html.erb
        index.html.erb
        show.html.erb
      sessions/
        new.html.erb
      shared/
        _category_tree.html.erb
        _errors.html.erb
        _flash.html.erb
        _product_card.html.erb
      users/
        new.html.erb
      wishlist_items/
        index.html.erb
  bin/
    docker-entrypoint
    rails
    rake
  config/
    application.rb
    boot.rb
    database.yml
    environment.rb
    importmap.rb
    puma.rb
    routes.rb
    storage.yml
    environments/
      development.rb
      production.rb
      test.rb
    initializers/
      filter_parameter_logging.rb
    locales/
      uk.yml
  db/
    schema.rb
    seeds.rb
    migrate/
      20261108100001_create_users.rb
      20261108100002_create_categories.rb
      20261108100003_create_products.rb
      20261108100004_create_carts.rb
      20261108100005_create_cart_items.rb
      20261108100006_create_orders.rb
      20261108100007_create_order_items.rb
      20261108100008_create_order_status_changes.rb
      20261108100009_create_reviews.rb
      20261108100010_create_wishlist_items.rb
      20261128100001_create_active_storage_tables.active_storage.rb
      20261128100002_add_delivery_cost_to_orders.rb
      20261128100003_create_payments.rb
      20261128100004_create_contact_messages.rb
    seed_images/
  docs/
  lib/
    product_photo_fetcher.rb
  public/
    robots.txt
  test/
    test_helper.rb
    integration/
      access_control_test.rb
      checkout_flow_test.rb
      contact_messages_test.rb
    models/
      cart_test.rb
      contact_message_test.rb
      order_test.rb
      user_test.rb
    services/
      card_payment_test.rb
      compatibility_checker_test.rb
      place_order_test.rb
  vendor/
    javascript/
```

## Походження файлів

| Файл | Походження |
|---|---|
| `.dockerignore` | власний код |
| `.gitignore` | згенеровано / стандартний каркас Rails |
| `Dockerfile` | власний код |
| `Gemfile` | згенеровано / стандартний каркас Rails |
| `Gemfile.lock` | — |
| `Rakefile` | згенеровано / стандартний каркас Rails |
| `config.ru` | згенеровано / стандартний каркас Rails |
| `render.yaml` | власний код |
| `.github/workflows/ci.yml` | власний код |
| `app/assets/config/manifest.js` | згенеровано / стандартний каркас Rails |
| `app/assets/stylesheets/application.css` | власний код |
| `app/controllers/application_controller.rb` | змішано (каркас + власні правки) |
| `app/controllers/cart_items_controller.rb` | власний код |
| `app/controllers/carts_controller.rb` | власний код |
| `app/controllers/contact_messages_controller.rb` | власний код |
| `app/controllers/home_controller.rb` | власний код |
| `app/controllers/orders_controller.rb` | власний код |
| `app/controllers/payments_controller.rb` | власний код |
| `app/controllers/products_controller.rb` | власний код |
| `app/controllers/reviews_controller.rb` | власний код |
| `app/controllers/sessions_controller.rb` | власний код |
| `app/controllers/users_controller.rb` | власний код |
| `app/controllers/wishlist_items_controller.rb` | власний код |
| `app/controllers/admin/base_controller.rb` | власний код |
| `app/controllers/admin/categories_controller.rb` | власний код |
| `app/controllers/admin/contact_messages_controller.rb` | власний код |
| `app/controllers/admin/dashboard_controller.rb` | власний код |
| `app/controllers/admin/orders_controller.rb` | власний код |
| `app/controllers/admin/products_controller.rb` | власний код |
| `app/controllers/admin/reports_controller.rb` | власний код |
| `app/controllers/admin/reviews_controller.rb` | власний код |
| `app/controllers/admin/users_controller.rb` | власний код |
| `app/helpers/application_helper.rb` | змішано (каркас + власні правки) |
| `app/javascript/application.js` | змішано (каркас + власні правки) |
| `app/models/application_record.rb` | згенеровано / стандартний каркас Rails |
| `app/models/cart.rb` | власний код |
| `app/models/cart_item.rb` | власний код |
| `app/models/category.rb` | власний код |
| `app/models/contact_message.rb` | власний код |
| `app/models/order.rb` | власний код |
| `app/models/order_item.rb` | власний код |
| `app/models/order_status_change.rb` | власний код |
| `app/models/payment.rb` | власний код |
| `app/models/product.rb` | власний код |
| `app/models/review.rb` | власний код |
| `app/models/user.rb` | власний код |
| `app/models/wishlist_item.rb` | власний код |
| `app/services/card_payment.rb` | власний код |
| `app/services/compatibility_checker.rb` | власний код |
| `app/services/place_order.rb` | власний код |
| `app/views/admin/categories/_form.html.erb` | власний код |
| `app/views/admin/categories/edit.html.erb` | власний код |
| `app/views/admin/categories/index.html.erb` | власний код |
| `app/views/admin/categories/new.html.erb` | власний код |
| `app/views/admin/contact_messages/index.html.erb` | власний код |
| `app/views/admin/contact_messages/show.html.erb` | власний код |
| `app/views/admin/dashboard/index.html.erb` | власний код |
| `app/views/admin/orders/index.html.erb` | власний код |
| `app/views/admin/orders/show.html.erb` | власний код |
| `app/views/admin/products/_form.html.erb` | власний код |
| `app/views/admin/products/edit.html.erb` | власний код |
| `app/views/admin/products/index.html.erb` | власний код |
| `app/views/admin/products/new.html.erb` | власний код |
| `app/views/admin/reports/show.html.erb` | власний код |
| `app/views/admin/reviews/index.html.erb` | власний код |
| `app/views/admin/users/index.html.erb` | власний код |
| `app/views/carts/show.html.erb` | власний код |
| `app/views/contact_messages/index.html.erb` | власний код |
| `app/views/contact_messages/new.html.erb` | власний код |
| `app/views/home/index.html.erb` | власний код |
| `app/views/layouts/admin.html.erb` | власний код |
| `app/views/layouts/application.html.erb` | змішано (каркас + власні правки) |
| `app/views/orders/index.html.erb` | власний код |
| `app/views/orders/new.html.erb` | власний код |
| `app/views/orders/show.html.erb` | власний код |
| `app/views/payments/new.html.erb` | власний код |
| `app/views/products/_filters.html.erb` | власний код |
| `app/views/products/_pagination.html.erb` | власний код |
| `app/views/products/index.html.erb` | власний код |
| `app/views/products/show.html.erb` | власний код |
| `app/views/sessions/new.html.erb` | власний код |
| `app/views/shared/_category_tree.html.erb` | власний код |
| `app/views/shared/_errors.html.erb` | власний код |
| `app/views/shared/_flash.html.erb` | власний код |
| `app/views/shared/_product_card.html.erb` | власний код |
| `app/views/users/new.html.erb` | власний код |
| `app/views/wishlist_items/index.html.erb` | власний код |
| `bin/docker-entrypoint` | власний код |
| `bin/rails` | згенеровано / стандартний каркас Rails |
| `bin/rake` | згенеровано / стандартний каркас Rails |
| `config/application.rb` | змішано (каркас + власні правки) |
| `config/boot.rb` | згенеровано / стандартний каркас Rails |
| `config/database.yml` | змішано (каркас + власні правки) |
| `config/environment.rb` | згенеровано / стандартний каркас Rails |
| `config/importmap.rb` | згенеровано / стандартний каркас Rails |
| `config/puma.rb` | згенеровано / стандартний каркас Rails |
| `config/routes.rb` | змішано (каркас + власні правки) |
| `config/storage.yml` | згенеровано / стандартний каркас Rails |
| `config/environments/development.rb` | змішано (каркас + власні правки) |
| `config/environments/production.rb` | змішано (каркас + власні правки) |
| `config/environments/test.rb` | згенеровано / стандартний каркас Rails |
| `config/initializers/filter_parameter_logging.rb` | змішано (каркас + власні правки) |
| `config/locales/uk.yml` | власний код |
| `db/schema.rb` | — |
| `db/seeds.rb` | змішано (каркас + власні правки) |
| `db/migrate/20261108100001_create_users.rb` | змішано (каркас + власні правки) |
| `db/migrate/20261108100002_create_categories.rb` | змішано (каркас + власні правки) |
| `db/migrate/20261108100003_create_products.rb` | змішано (каркас + власні правки) |
| `db/migrate/20261108100004_create_carts.rb` | змішано (каркас + власні правки) |
| `db/migrate/20261108100005_create_cart_items.rb` | змішано (каркас + власні правки) |
| `db/migrate/20261108100006_create_orders.rb` | змішано (каркас + власні правки) |
| `db/migrate/20261108100007_create_order_items.rb` | змішано (каркас + власні правки) |
| `db/migrate/20261108100008_create_order_status_changes.rb` | змішано (каркас + власні правки) |
| `db/migrate/20261108100009_create_reviews.rb` | змішано (каркас + власні правки) |
| `db/migrate/20261108100010_create_wishlist_items.rb` | змішано (каркас + власні правки) |
| `db/migrate/20261128100001_create_active_storage_tables.active_storage.rb` | згенеровано / стандартний каркас Rails |
| `db/migrate/20261128100002_add_delivery_cost_to_orders.rb` | змішано (каркас + власні правки) |
| `db/migrate/20261128100003_create_payments.rb` | змішано (каркас + власні правки) |
| `db/migrate/20261128100004_create_contact_messages.rb` | змішано (каркас + власні правки) |
| `lib/product_photo_fetcher.rb` | власний код |
| `public/robots.txt` | згенеровано / стандартний каркас Rails |
| `test/test_helper.rb` | змішано (каркас + власні правки) |
| `test/integration/access_control_test.rb` | власний код |
| `test/integration/checkout_flow_test.rb` | власний код |
| `test/integration/contact_messages_test.rb` | власний код |
| `test/models/cart_test.rb` | власний код |
| `test/models/contact_message_test.rb` | власний код |
| `test/models/order_test.rb` | власний код |
| `test/models/user_test.rb` | власний код |
| `test/services/card_payment_test.rb` | власний код |
| `test/services/compatibility_checker_test.rb` | власний код |
| `test/services/place_order_test.rb` | власний код |
