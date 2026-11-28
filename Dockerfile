# [ВЛАСНИЙ КОД] Образ для розгортання на Render (production, SQLite, Puma)
FROM ruby:3.3-slim

RUN apt-get update -qq && \
    apt-get install -y --no-install-recommends build-essential libyaml-dev pkg-config tzdata && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /app
ENV RAILS_ENV=production \
    RAILS_SERVE_STATIC_FILES=1 \
    BUNDLE_JOBS=4

# Спочатку лише Gemfile — шар із гемами кешується між збірками
COPY Gemfile Gemfile.lock ./
RUN bundle lock --add-platform x86_64-linux && bundle install

COPY . .
RUN mkdir -p storage tmp log
RUN SECRET_KEY_BASE_DUMMY=1 ruby bin/rails assets:precompile

EXPOSE 10000
CMD ["sh", "bin/docker-entrypoint"]
